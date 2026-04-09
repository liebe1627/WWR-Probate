targetScope = 'subscription'

param resourceGroupParams object
param location string
param tags object
param virtualNetworks array
param networkSecurityGroups array
param keyVault object
param sharedResourceGroup string
param storageAccounts object
param containerEnvironment object
param containerApps object
param userAssignedManagedIdentity object
param logAnalyticsWorkspace object

resource OperationalInsights 'Microsoft.OperationalInsights/workspaces@2022-10-01' existing = {
  name: logAnalyticsWorkspace.name
  scope: az.resourceGroup(logAnalyticsWorkspace.resourceGroupName)
}

module resourceGroup 'ResourceGroup/resourceGroup.bicep' = {
  name: uniqueString(resourceGroupParams.name)
  params: {
    name: resourceGroupParams.name
    location: location
    tags: tags
  }
}

module networkSecurityGroup 'NetworkSecurityGroups/networkSecurityGroup.bicep' = [
  for nsg in networkSecurityGroups: {
    name: uniqueString(nsg.name, location)
    scope: az.resourceGroup(resourceGroupParams.name)
    dependsOn: [resourceGroup]
    params: {
      name: nsg.name
      location: location
      securityRules: nsg.securityRules
      tags: tags
    }
  }
]

module virtualNetwork 'VirtualNetwork/virtualNetwork.bicep' = [
  for vnet in virtualNetworks: {
    name: uniqueString(vnet.name)
    scope: az.resourceGroup(resourceGroupParams.name)
    dependsOn: [networkSecurityGroup]
    params: {
      name: vnet.name
      location: location
      addressPrefixes: vnet.addressPrefixes
      subnets: [
        for snet in vnet.subnets: {
          name: snet.name
          addressPrefix: snet.addressPrefix
          networkSecurityGroupResourceId: contains(snet, 'nsgName')
            ? networkSecurityGroup[indexOf(map(networkSecurityGroups, n => n.name), snet.nsgName)].outputs.nsgId
            : null
        }
      ]
      tags: tags
    }
  }
]

module Vault 'KeyVault/keyVault.bicep' = {
  scope: az.resourceGroup(resourceGroupParams.name)
  name: uniqueString(keyVault.name)
  params: {
    name: keyVault.name
    enablePurgeProtection: keyVault.enablePurgeProtection
    location: location
    sku: keyVault.sku
    publicNetworkAccess: keyVault.publicNetworkAccess
    privateEndpoints: [
      for pvtend in keyVault.privateEndpoints: {
        subnetResourceId: filter(
          virtualNetwork[indexOf(map(virtualNetworks, v => v.name), pvtend.vnetName)].outputs.subnets,
          s => s.name == pvtend.subnetResourceName
        )[0].id
        name: pvtend.name
        customNetworkInterfaceName: pvtend.customNetworkInterfaceName
        privateDnsZoneGroup: contains(pvtend, 'privateDnsZoneResourceName')
          ? {
              privateDnsZoneGroupConfigs: [
                {
                  privateDnsZoneResourceId: resourceId(
                    subscription().subscriptionId,
                    sharedResourceGroup,
                    'Microsoft.Network/privateDnsZones',
                    pvtend.privateDnsZoneResourceName
                  )
                }
              ]
            }
          : null
      }
    ]
    tags: tags
  }
}

module storageAccount 'StorageAccount/storageAccount.bicep' = {
  scope: az.resourceGroup(resourceGroupParams.name)
  name: uniqueString(storageAccounts.name)
  params: {
    accessTier: storageAccounts.accessTier
    location: location
    name: storageAccounts.name
    privateEndpoints: [
      for pvtend in storageAccounts.privateEndpoints: {
        subnetResourceId: filter(
          virtualNetwork[indexOf(map(virtualNetworks, v => v.name), pvtend.vnetName)].outputs.subnets,
          s => s.name == pvtend.subnetResourceName
        )[0].id
        name: pvtend.name
        service: pvtend.service
        customNetworkInterfaceName: pvtend.customNetworkInterfaceName
        privateDnsZoneGroup: contains(pvtend, 'privateDnsZoneResourceName')
          ? {
              privateDnsZoneGroupConfigs: [
                {
                  privateDnsZoneResourceId: resourceId(
                    subscription().subscriptionId,
                    sharedResourceGroup,
                    'Microsoft.Network/privateDnsZones',
                    pvtend.privateDnsZoneResourceName
                  )
                }
              ]
            }
          : null
      }
    ]
    publicNetworkAccess: storageAccounts.publicNetworkAccess
    sku: storageAccounts.sku
    tags: tags
  }
}

module containerEnv 'ContainerEnvironment/containerEnvironment.bicep' = {
  scope: az.resourceGroup(resourceGroupParams.name)
  params: {
    name: containerEnvironment.name
    appLogsConfiguration: {
      destination: containerEnvironment.logsDestination
      logAnalyticsWorkspaceResourceId: resourceId(
        subscription().subscriptionId,
        sharedResourceGroup,
        'Microsoft.OperationalInsights/workspaces',
        containerEnvironment.logAnalyticsWorspaceName
      )
    }
    location: location
    tags: tags
  }
}

module uami 'UserAssignedManagedIdentity/userAssignedManagedIdentity.bicep' = {
  scope: az.resourceGroup(resourceGroupParams.name)
  params: {
    name: userAssignedManagedIdentity.name
    location: location
    tags: tags
  }
}

module containerApp 'ContainerApp/containerApp.bicep' = {
  scope: az.resourceGroup(resourceGroupParams.name)
  dependsOn: [uami]
  params: {
    name: containerApps.name
    containers: containerApps.containers
    environmentResourceId: containerEnv.outputs.containerEnvId
    location: location
    managedIdentities: {
      userAssignedResourceIds: [uami.outputs.resourceId]
    }
    registries:[
      for registry in containerApps.registries:{
        server: registry.server
        identity: uami.outputs.resourceId
      }
    ]
    diagnosticSettings: [
      {
        metricCategories: containerApps.metricCategory
        name: 'customSetting'
        workspaceResourceId: OperationalInsights.id
      }
    ]
    ingressAllowInsecure: containerApps.ingressAllowInsecure
    ingressExternal: containerApps.ingressExternal
    ingressTargetPort: containerApps.ingressTargetPort
    tags: tags
  }
}
