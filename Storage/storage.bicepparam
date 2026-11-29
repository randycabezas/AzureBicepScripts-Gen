using './storage.bicep'

// Supply the required variables before building or deploying. The RDP source CIDR is optional.
// Use the powershell script provided in this repository to se the values before running this script
param storageAccountName = 'ussa1'
param environmentType = 'Dev'
// param fileShareName = 'files'
