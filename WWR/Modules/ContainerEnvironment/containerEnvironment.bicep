param name string
param appLogsConfiguration object
param location string
param tags object

module managedEnvironment 'br/public:avm/res/app/managed-environment:0.13.1' = {
  params: {
    name: name
    appLogsConfiguration:appLogsConfiguration
    location: location
    zoneRedundant: false
    tags:tags
  }
}

output containerEnvId string = managedEnvironment.outputs.resourceId
