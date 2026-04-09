param name string
param location string
param publicNetworkAccessForIngestion string
param publicNetworkAccessForQuery string
param tags object
param sku string

module workspace 'br/public:avm/res/operational-insights/workspace:0.15.0' = {
  params: {
    name: name
    location: location
    skuName: sku //'Standard'
    publicNetworkAccessForIngestion: publicNetworkAccessForIngestion
    publicNetworkAccessForQuery: publicNetworkAccessForQuery
    tags: tags
  }
}

output workspaceId string = workspace.outputs.resourceId
