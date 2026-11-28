@description('Azure region for all resources.')
param location string = resourceGroup().location

@description('Name of the virtual machine. The default is stable for this resource group.')
@minLength(1)
@maxLength(55)
param virtualMachineName string = 'ws-${uniqueString(resourceGroup().id)}'

@description('Windows 11-capable AMD D-series size (2 vCPUs, 8 GiB). Requires DASv5 quota in the selected region. optional: Standard_B2als_v2')
param virtualMachineSize string = 'Standard_D2as_v5'

@description('Local administrator username.')
@minLength(1)
@maxLength(20)
param adminUsername string

@secure()
@description('Local administrator password.')
param adminPassword string

@description('Optional public IPv4 CIDR allowed to connect over RDP. If empty, no inbound RDP allow rule is created.')
param allowedRdpSourceIp string = ''

@description('Name of Network Security Group to Assign')
param vmNSG string = '${virtualMachineName}-nsg'

@description('Name of Virtual Network to Assign')
param vmVNET string = '${virtualMachineName}-vnet'

@description('Name of Public IP Address to Assign')
param vmPIP string = '${virtualMachineName}-pip'

@description('Name of Network Interface Connection to Assign')
param vmNIC string = '${virtualMachineName}-nic'

@description('The Windows version for the VM. This will pick a fully patched image of this given Windows version.')
@allowed([
  '2016-datacenter-gensecond'
  '2016-datacenter-server-core-g2'
  '2016-datacenter-server-core-smalldisk-g2'
  '2016-datacenter-smalldisk-g2'
  '2019-datacenter-core-g2'
  '2019-datacenter-core-smalldisk-g2'
  '2019-datacenter-core-with-containers-g2'
  '2019-datacenter-core-with-containers-smalldisk-g2'
  '2019-datacenter-gensecond'
  '2019-datacenter-smalldisk-g2'
  '2019-datacenter-with-containers-g2'
  '2019-datacenter-with-containers-smalldisk-g2'
  '2022-datacenter-azure-edition'
  '2022-datacenter-azure-edition-core'
  '2022-datacenter-azure-edition-core-smalldisk'
  '2022-datacenter-azure-edition-smalldisk'
  '2022-datacenter-core-g2'
  '2022-datacenter-core-smalldisk-g2'
  '2022-datacenter-g2'
  '2022-datacenter-smalldisk-g2'
  '2025-datacenter-azure-edition'
  '2025-datacenter-azure-edition-core'
  '2025-datacenter-azure-edition-core-smalldisk'
  '2025-datacenter-azure-edition-smalldisk'
  '2025-datacenter-core'
  '2025-datacenter-core-g2'
  '2025-datacenter-core-smalldisk'
  '2025-datacenter-core-smalldisk-g2'
  '2025-datacenter-g2'
  '2025-datacenter-smalldisk'
  '2025-datacenter-smalldisk-g2'
])
param OSVersion string = '2025-datacenter-g2'


var computerName = take(replace(virtualMachineName, '-', ''), 15)

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-01-01' = {
  name: vmNSG
  location: location
  properties: {
    securityRules: empty(allowedRdpSourceIp) ? [] : [
      {
        name: 'Allow-RDP-Inbound'
        properties: {
          priority: 1000
          protocol: 'Tcp'
          access: 'Allow'
          direction: 'Inbound'
          sourceAddressPrefix: allowedRdpSourceIp
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '3389'
        }
      }
    ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-01-01' = {
  name: vmVNET
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
  }
}

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2024-01-01' = {
  parent: vnet
  name: 'default'
  properties: {
    addressPrefix: '10.0.1.0/24'
  }
}

resource publicIp 'Microsoft.Network/publicIPAddresses@2024-01-01' = {
  name: vmPIP
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-01-01' = {
  name: vmNIC
  location: location
  properties: {
    networkSecurityGroup: {
      id: nsg.id
    }
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          subnet: {
            id: subnet.id
          }
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: publicIp.id
          }
        }
      }
    ]
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2024-07-01' = {
  name: virtualMachineName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: virtualMachineSize
    }
    storageProfile: {
      imageReference: {
        publisher: 'MicrosoftWindowsServer'
        offer: 'WindowsServer'
        sku: OSVersion
        version: 'latest'
      }
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'StandardSSD_LRS'
        }
      }
    }
    osProfile: {
      computerName: computerName
      adminUsername: adminUsername
      adminPassword: adminPassword
      windowsConfiguration: {
        enableAutomaticUpdates: true
        provisionVMAgent: true
        timeZone: 'UTC'
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
        }
      ]
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
  }
}

output vmName string = vm.name
output vmComputerName string = vm.properties.osProfile.computerName
output vmId string = vm.id
output vmLocation string = vm.location
output vmAdminUser string = vm.properties.osProfile.adminUsername
output vmOSVersion string = vm.properties.storageProfile.imageReference.sku
output vmPublicIp string = publicIp.properties.ipAddress
output vmPrivateIp string = nic.properties.ipConfigurations[0].properties.privateIPAddress
