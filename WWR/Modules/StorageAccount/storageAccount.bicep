param name string
param location string
param privateEndpoints array
param sku string
param tags object
param accessTier string
param publicNetworkAccess string

module storageAccount 'br/public:avm/res/storage/storage-account:0.32.0' = {
  params: {
    name: name
    location: location
    privateEndpoints: privateEndpoints
    publicNetworkAccess: publicNetworkAccess
    skuName: sku
    accessTier: accessTier
    tags: tags
  }
}
