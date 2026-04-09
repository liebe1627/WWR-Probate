targetScope = 'subscription'

param name string
param location string
param tags object

module resourceGroup 'br/public:avm/res/resources/resource-group:0.4.3' = {
  params: {
    name: name
    location: location
    tags: tags
  }
}
