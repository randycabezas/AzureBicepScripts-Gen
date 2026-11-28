@description('Azure region for all resources.')
param location string = resourceGroup().location

@description('Name of the virtual machine. The default is stable for this resource group.')
@minLength(1)
@maxLength(55)
param virtualMachineName string = 'win11-${uniqueString(resourceGroup().id)}'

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

var computerName = take(replace(virtualMachineName, '-', ''), 15)

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-01-01' = {
  name: '${virtualMachineName}-nsg'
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
  name: '${virtualMachineName}-vnet'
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
    addressPrefix: '10.0.0.0/24'
  }
}

resource publicIp 'Microsoft.Network/publicIPAddresses@2024-01-01' = {
  name: '${virtualMachineName}-pip'
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-01-01' = {
  name: '${virtualMachineName}-nic'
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
        publisher: 'microsoftwindowsdesktop'
        offer: 'windows-11'
        sku: 'win11-25h2-pro'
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
    licenseType: 'Windows_Client'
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
