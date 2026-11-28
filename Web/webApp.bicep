param location string = resourceGroup().location
param storageAccountName string = 'rc${uniqueString(string(utcNow()))}sa'
param appServiceAppName string = 'rc${uniqueString(string(utcNow()))}-app'

@allowed([
  'Prod'
  'Dev'
])
param environmentType string = 'Dev'

var storageAccountSkuName = (environmentType == 'prod') ? 'Standard_GRS' : 'Standard_LRS'

resource storageAccount 'Microsoft.Storage/storageAccounts@2026-09-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: storageAccountSkuName
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
  }
}

module appService 'modules/appService.bicep' = {
  name: 'appService'
  params: {
    location: location
    appServiceAppName: appServiceAppName
    environmentType: environmentType
    // appServicePlanName: 'ENTER_A_SERVICE_PLAN_NAME_or_ONE_WILL_BE_AUTO_GENERATED'
  }
}

output appServiceAppHostName string = appService.outputs.appServiceAppHostName
