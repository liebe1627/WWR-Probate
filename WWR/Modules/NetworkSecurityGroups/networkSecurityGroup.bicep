param name string
param securityRules array
param tags object
param location string

module networkSecurityGroup 'br/public:avm/res/network/network-security-group:0.5.2' = {
  params: {
    name: name
    location: location
    securityRules: securityRules
    tags: tags
  }
}

output nsgId string = networkSecurityGroup.outputs.resourceId
output nsgName string = networkSecurityGroup.outputs.name
