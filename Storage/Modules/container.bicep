// -----------------------------------------------------------------------------------------
//
// CAREFUL NOTICE:
// In this script we use: ${uniqueString(string(utcNow()))} 
// to generate a UNIQUE name each time this script runs.
//
// -----------------------------------------------------------------------------------------
param storageContainerName string = 'rc-${uniqueString(string(utcNow()))}-sc'
param storageAcctName string

// Container name append default or pass parameter.
param containerName string = 'default'

// -----------------------------------------------------------------------------------------
//
//                            NOTICE: for Blob Service Name
//
// Add the second name segment (default) to the blob service resource.
// If your storage account is:
// resource sa 'Microsoft.Storage/storageAccounts@2023-01-01' = {
//   name: 'rcbs-podzkzajeieyi'
//   ...
// }
// Then the blob service must be:
// resource blob 'Microsoft.Storage/storageAccounts/blobServices@2023-01-01' = {
//   name: '${storageAcctName}/${containerName}' 
// // EXAMPLE: ---> name: 'rcbs-podzkzajeieyi/default'
// }
// This satisfies Azure’s requirement that the name and type have matching segment counts
//
// You may also try and set containerName to something dynamic if needed. In case of multiple
// blob services. If Not it will set to 'default'
// -----------------------------------------------------------------------------------------
param blobServiceName string = '${storageAcctName}/${containerName}'

// Create the default blob service
resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2022-09-01' = {
  name: blobServiceName
  properties: {}
}

// Create a blob container
resource container 'Microsoft.Storage/storageAccounts/blobServices/containers@2022-09-01' = {
  name: storageContainerName
  parent: blobService
  properties: {
    metadata: {
      key: 'value'
    }
  }
}

output containerName string = container.name
output blobServiceName string = blobServiceName
output storageContainerName string = storageContainerName
