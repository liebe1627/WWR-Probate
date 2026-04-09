param name string
param sku string
param diagnosticSettings array
param location string
param privateEndpoints array
param tags object
// param roleAssignments array

module registry 'br/public:avm/res/container-registry/registry:0.11.0' = {
  params: {
    name: name
    acrSku: sku
    location: location
    diagnosticSettings: diagnosticSettings
    exportPolicyStatus:'enabled'
    // roleAssignments: roleAssignments
    privateEndpoints: privateEndpoints
    // publicNetworkAccess:'Enabled'
    // [
    //   {
    //     privateDnsZoneGroup: {
    //       privateDnsZoneGroupConfigs: [
    //         {
    //           privateDnsZoneResourceId: '<privateDnsZoneResourceId>'
    //         }
    //       ]
    //     }
    //     subnetResourceId: '<subnetResourceId>'
    //     tags: {
    //       Environment: 'Non-Prod'
    //       'hidden-title': 'This is visible in the resource name'
    //       Role: 'DeploymentValidation'
    //     }
    //   }
    // ]
    tags: tags
  }
}
