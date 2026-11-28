using './windows11-vm-single-standard.bicep'

// Supply the required variables before building or deploying. The RDP source CIDR is optional.
// Use the powershell script provided in this repository to se the values before running this script
param adminUsername = readEnvironmentVariable('VM_ADMIN_USERNAME')
param adminPassword = readEnvironmentVariable('VM_ADMIN_PASSWORD')
param allowedRdpSourceIp = readEnvironmentVariable('VM_ALLOWED_RDP_SOURCE_IP', '')
