using './2025dceg2-vm-single-standard.bicep'

// Supply the required variables before building or deploying. The RDP source CIDR is optional.
// Use the powershell script provided in this repository to se the values before running this script
param adminUsername = readEnvironmentVariable('VM_ADMIN_USERNAME', 'azureadmin')
param adminPassword = readEnvironmentVariable('VM_ADMIN_PASSWORD', 'Testing123456')
param allowedRdpSourceIp = readEnvironmentVariable('VM_ALLOWED_RDP_SOURCE_IP', '')
param virtualMachineSize ='Standard_B2als_v2' 

// -----
// Additional Parameters for this Bicep.
//
// -----
//
// param virtualMachineName = 'test-vm1'
// param vmNSG = 'rc-ncus-nsg-01'
// param vmVNET = 'rc-ncus-vnet-01'
// param vmPIP = 'test-vm1-pip0'
// param vmNIC = 'test-vm1-nic01'
// param OSVersion = '2025-datacenter-g2'
