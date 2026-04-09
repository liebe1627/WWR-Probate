param name string
param tags object
param virtualNetworkLinks array

module privateDnsZone 'br/public:avm/res/network/private-dns-zone:0.8.1' = {
  params: {
    name: name
    location: 'global'
    tags: tags
    virtualNetworkLinks: virtualNetworkLinks
    // [
    //   {
    //     registrationEnabled: true
    //     virtualNetworkResourceId: '<virtualNetworkResourceId>'
    //   }
    // ]
  }
}
