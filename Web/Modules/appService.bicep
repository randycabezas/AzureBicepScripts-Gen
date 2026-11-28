param location string
param appServiceAppName string
param appServicePlanName string = 'rc-${uniqueString(string(utcNow()))}-asp'

@allowed([
  'Prod'
  'Dev'
])
param environmentType string

var appServicePlanSkuName = (environmentType == 'prod') ? 'P2v3' : 'F1'

resource appServicePlan 'Microsoft.Web/serverfarms@2024-04-01' = {
  name: appServicePlanName
  location: location
  sku: {
    name: appServicePlanSkuName
  }
}

resource appServiceApp 'Microsoft.Web/sites@2024-04-01' = {
  name: appServiceAppName
  location: location
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
  }
}

output appServiceAppHostName string = appServiceApp.properties.defaultHostName
output appServicePlanName string = appServicePlanName
output appServerFarmId string = appServicePlan.id
