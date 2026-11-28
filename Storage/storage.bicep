param location string = resourceGroup().location
param storageAccountName string = 'rc${uniqueString(string(utcNow()))}sa'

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
  tags: {
    Environment: environmentType
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
    allowCrossTenantReplication: true
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        queue: {
          keyType: 'Service'
        }
        table: {
          keyType: 'Service'
        }
      }
    }
    isHnsEnabled: false
    isNfsV3Enabled: false
    isSftpEnabled: false
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      defaultAction: 'Allow'
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
}

module saContainer 'Modules/container.bicep' = {
  name: 'saContainer'
  params : {
    storageAcctName: storageAccountName
  }
}

output storageAcctName string = storageAccount.name
output containerName string = saContainer.outputs.containerName
output blobServiceName string = saContainer.outputs.blobServiceName
output storageContainerName string = saContainer.outputs.storageContainerName
