param name string
param enablePurgeProtection bool
param location string
param sku string
param privateEndpoints array = [{}]
param publicNetworkAccess string
param tags object

module vault 'br/public:avm/res/key-vault/vault:0.13.3' = {
  params: {
    // Required parameters
    name: name
    // Non-required parameters
    enablePurgeProtection: enablePurgeProtection
    location: location
    sku: sku
    privateEndpoints: privateEndpoints
    publicNetworkAccess: publicNetworkAccess
    tags:tags

  }
}
