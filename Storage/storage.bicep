param location string = resourceGroup().location
param storageAccountName string = 'sa${uniqueString(string(utcNow()))}'
// param fileShareName string

@allowed([
  'Prod'
  'Dev'
])
param environmentType string = 'Dev'

// Setting SKU based on the type of environment we are deploying to.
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

// ------- 
// Load File Share module. This module may error due to timing.
// Modification needed.
//
// -------
//
// module fileShare 'Modules/fileshare.bicep' = {
//   name: 'saFileShare'
//   params : {
//     storageAcctName: storageAccountName
//     fileShareName: fileShareName
//   }
// }

output storageAcctName string = storageAccount.name
output containerName string = saContainer.outputs.containerName
output blobServiceName string = saContainer.outputs.blobServiceName
output storageContainerName string = saContainer.outputs.storageContainerName
// output fileShareName string = fileShare.name
