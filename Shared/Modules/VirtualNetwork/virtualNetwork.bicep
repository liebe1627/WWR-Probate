param addressPrefixes array
param name string
param location string
param subnets array
param tags object

module virtualNetwork 'br/public:avm/res/network/virtual-network:0.7.2' = {
  params: {
    addressPrefixes: addressPrefixes
    name: name
    location: location
    subnets: subnets
    tags: tags
  }
}

output vnetName string = virtualNetwork.outputs.name
output vnetId string = virtualNetwork.outputs.resourceId

output snetName array = virtualNetwork.outputs.subnetNames
output snetIds array = virtualNetwork.outputs.subnetResourceIds
output subnets array = [
  for i in range(0, length(subnets)): {
    name: subnets[i].name
    id: virtualNetwork.outputs.subnetResourceIds[i]
  }
]

