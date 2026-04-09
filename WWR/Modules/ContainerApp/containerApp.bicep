param name string
param containers array
param environmentResourceId string
param location string
param tags object
param managedIdentities object
param registries array
param ingressExternal bool
param ingressTargetPort int
param ingressAllowInsecure bool
param diagnosticSettings array

module containerApp 'br/public:avm/res/app/container-app:0.20.0' = {
  params: {
    containers: containers
    environmentResourceId: environmentResourceId
    name: name
    managedIdentities: managedIdentities
    ingressAllowInsecure: ingressAllowInsecure
    diagnosticSettings: diagnosticSettings
    ingressExternal: ingressExternal
    ingressTargetPort: ingressTargetPort
    registries: registries
    location: location
    tags: tags
  }
}
