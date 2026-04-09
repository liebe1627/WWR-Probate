param name string
param location string
param tags object

module userAssignedIdentity 'br/public:avm/res/managed-identity/user-assigned-identity:0.5.0' = {
  params: {
    name: name
    location: location
    tags: tags
  }
}


output principalId string = userAssignedIdentity.outputs.principalId
output resourceId string = userAssignedIdentity.outputs.resourceId
