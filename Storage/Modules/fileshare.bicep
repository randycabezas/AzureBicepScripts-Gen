// -----------------------------------------------------------------------------------------
//     File Share creation Module
//     Can Be Run standalone or in a main bicep file.
// -----------------------------------------------------------------------------------------

// get the Storage Account name passed in. 
param storageAcctName string

// Create a new file share name with limits 3-63 chars string
@minLength(3)
@maxLength(63)
param fileShareName string = 'files'

// Container name append default or pass parameter.
param containerName string = 'default'

// -----------------------------------------------------------------------------------------
//
//                            NOTICE: for File Share Name
//
// Add the second name segment (default) to the blob service resource.
// If your storage account is:
// resource sa 'Microsoft.Storage/storageAccounts@2023-01-01' = {
//   name: 'rcbs-podzkzajeieyi'
//   ...
// }
// Then the File Share service must be:
// resource fileShare 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-09-01' = {
//   name: '${saName}/${containerName}/${fileShareName}' 
// // EXAMPLE: ---> name: 'rcbs-podzkzajeieyi/default/Profiles'
// }
// This satisfies Azure’s requirement that the name and type have matching segment counts
//
// You may also try and set containerName to something dynamic if needed. In case of multiple
// blob services. If Not it will set to 'default'
// -----------------------------------------------------------------------------------------
// Create the default fileShare service
resource fileShare 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-09-01' = {
  name: '${storageAcctName}/${containerName}/${toLower(fileShareName)}'
}

output fileShareName string = fileShare.name
//--------------------------------------------------------------------------------------------------------------------
