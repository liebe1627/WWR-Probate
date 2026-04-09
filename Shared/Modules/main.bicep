targetScope = 'subscription'

param resourceGroupParams object
param location string
param tags object
param virtualNetworks array
param networkSecurityGroups array
param contRegistry object
param sharedResourceGroup string
param privateDNSZones array
param logAnalytic object
param storageAccounts object
param userAssignedManagedIdentity object

// resource uami 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
//   name: userAssignedManagedIdentity.name
//   scope: az.resourceGroup(userAssignedManagedIdentity.resourceGroupName)
// }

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

module privateDNSZone 'PrivateDNSZone/privatednsZone.bicep' = [
  for dns in privateDNSZones: {
    name: uniqueString(dns.name)
    scope: az.resourceGroup(resourceGroupParams.name)
    params: {
      name: dns.name
      virtualNetworkLinks: [
        {
          registrationEnabled: false
          virtualNetworkResourceId: virtualNetwork[0].outputs.vnetId
        }
      ]
      tags: tags
    }
  }
]

module logAnalyticWorkspace 'LogAnalyticsWorkspace/logAnalyticsWorkspace.bicep' = {
  scope: az.resourceGroup(resourceGroupParams.name)
  name: uniqueString(logAnalytic.name)
  params: {
    location: location
    name: logAnalytic.name
    publicNetworkAccessForIngestion: logAnalytic.publicNetworkAccessForIngestion
    publicNetworkAccessForQuery: logAnalytic.publicNetworkAccessForQuery
    sku: logAnalytic.sku
    tags: tags
  }
}

module containerRegistry 'ContainerRegistry/containerRegistry.bicep' = {
  name: uniqueString(contRegistry.name)
  scope: az.resourceGroup(resourceGroupParams.name)
  dependsOn: [privateDNSZone]
  params: {
    name: contRegistry.name
    location: location
    privateEndpoints: [
      for pvtend in contRegistry.privateEndpoints: {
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
                    resourceGroupParams.name,
                    'Microsoft.Network/privateDnsZones',
                    pvtend.privateDnsZoneResourceName
                  )
                }
              ]
            }
          : null
      }
    ]
    // roleAssignments: [
    //   for role in contRegistry.roleAssignment:{ 
    //     principalId: uami.properties.principalId
    //     roleDefinitionIdOrName: role.roleDefinitionIdOrName
    //   }
    // ]
    diagnosticSettings: [
      {
        metricCategories: contRegistry.metricCategory
        name: 'customSetting'
        workspaceResourceId: logAnalyticWorkspace.outputs.workspaceId
      }
    ]
    sku: contRegistry.sku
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
                    resourceGroupParams.name,
                    'Microsoft.Network/privateDnsZones',
                    pvtend.privateDnsZoneResourceName
                  )
                }
              ]
            }
          : null
      }
    ]
    diagnosticSettings: [
      {
        metricCategories: storageAccounts.metricCategory
        name: 'customSetting'
        workspaceResourceId: logAnalyticWorkspace.outputs.workspaceId
      }
    ]
    publicNetworkAccess: storageAccounts.publicNetworkAccess
    sku: storageAccounts.sku
    tags: tags
  }
}
