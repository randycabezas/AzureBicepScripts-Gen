# Azure Bicep Scripts

A collection of Azure Bicep templates and a PowerShell helper for deploying templates to an Azure resource group. These scripts are intended for learning and experimentation; review each template and its parameters before deploying it to a subscription.

## Contents

| Path | Description |
| --- | --- |
| `loadbicep.ps1` | Interactive Azure PowerShell deployment helper. Selects a subscription context and resource group, optionally browses for a template and parameter file, validates the deployment, and requests confirmation unless `-Force` is used. |
| `loadvariables.ps1` | Dot-sourceable console menu for configuring the VM administrator username and password, optional allowed RDP CIDR, and optional default Azure location in the current PowerShell process. |
| `Storage/storage.bicep` | Creates a StorageV2 account and deploys a default blob service and container through `Storage/Modules/container.bicep`. |
| `Storage/Modules/container.bicep` | Creates a blob service and blob container under an existing storage account. |
| `Storage/Modules/fileshare.bicep` | Creates a file share in an existing storage account. It can be run standalone or used from another template. |
| `Web/webApp.bicep` | Creates a storage account and deploys an App Service plan and web app through `Web/Modules/appService.bicep`. |
| `LICENSE` | MIT License. |

## Virtual machine templates

VM templates are organized by deployment size and operating-system role.

### Ready to use

| Path | Description |
| --- | --- |
| `VM/Single/SRV/2025dceg2-vm-single-standard.bicep` | Single Windows Server 2025 Datacenter VM with Trusted Launch, VNet, subnet, NSG, standard static public IP, and NIC. |
| `VM/Single/SRV/2025dceg2-vm-single-standard.bicepparam` | Environment-variable-backed parameter file for the Windows Server 2025 template. |
| `VM/Single/WKS/windows11-vm-single-standard.bicep` | Single Windows 11 Pro VM with Trusted Launch, VNet, subnet, NSG, standard static public IP, and NIC. |
| `VM/Single/WKS/windows11-vm-single-standard.bicepparam` | Environment-variable-backed parameter file for the Windows 11 template. |

The ready VM templates use these environment variables:

- `VM_ADMIN_USERNAME`: administrator username.
- `VM_ADMIN_PASSWORD`: administrator password.
- `VM_ALLOWED_RDP_SOURCE_IP`: optional IPv4 CIDR allowed to use RDP; use an empty or unset value to omit the RDP rule.

Both parameter files override the template's default VM size with `Standard_B2als_v2`.

### Additional VM areas

The following files are currently placeholders marked `// NOT READY` and should not be expected to deploy:

| Area | Files |
| --- | --- |
| Single server | `VM/Single/SRV/2025dceg2-vm-single-iis.bicep`, `VM/Single/SRV/UbuntuLTS-vm-single-LAMP.bicep`, `VM/Single/SRV/UbuntuLTS-vm-single-standard.bicep` |
| Multiple servers | `VM/Multi/SRV/2025dceg2-vm-2srv-VMSS-standard.bicep`, `VM/Multi/SRV/2025dceg2-vm-2srv-standalone-standard.bicep`, `VM/Multi/SRV/2025dceg2-vm-3srv-VMSS-standard.bicep`, `VM/Multi/SRV/2025dceg2-vm-3srv-standalone-standard.bicep`, `VM/Multi/SRV/UbuntuLTS-vm-2srv-standard.bicep`, `VM/Multi/SRV/UbuntuLTS-vm-3srv-standard.bicep` |
| Multiple workstations | `VM/Multi/WKS/windows11-vm-3wks-standard.bicep` |

## Prerequisites

- An Azure subscription and permission to deploy resources to the target resource group.
- PowerShell with the Azure PowerShell modules installed and an authenticated Azure context. The loader checks for `Az.Accounts` and uses Azure resource-management cmdlets.
- The Bicep tooling required by your Azure deployment workflow.

## Deploy with the PowerShell helper

The latest related PowerShell templates are available in [randycabezas/AzurePowershellTemplates](https://github.com/randycabezas/AzurePowershellTemplates).

From this directory, run:

```powershell
.\loadbicep.ps1
```

The helper prompts you to connect to Azure if there is no active session, lets you choose a resource group and template, validates the template, then asks for confirmation before deploying. On Windows it opens a file picker when available; otherwise it uses a console prompt.

You can also supply values as parameters:

```powershell
.\loadbicep.ps1 `
  -SubscriptionId "00000000-0000-0000-0000-000000000000" `
  -ResourceGroupName "my-resource-group" `
  -TemplateFile ".\Storage\storage.bicep"
```

For a template that uses a Bicep parameter file, also pass:

```powershell
.\loadbicep.ps1 `
  -ResourceGroupName "my-resource-group" `
  -TemplateFile ".\VM\Single\WKS\windows11-vm-single-standard.bicep" `
  -TemplateParameterFile ".\VM\Single\WKS\windows11-vm-single-standard.bicepparam"
```

Other supported parameters include `TenantId`, `Location`, `EnvironmentTag`, `TemplateParameterFile`, and `Force`. `-Force` skips the helper's deployment confirmation prompt. `-WhatIf` can be used to preview the deployment action supported by the script.

## Configure environment variables

The Windows 11 VM parameter file reads `VM_ADMIN_USERNAME` and `VM_ADMIN_PASSWORD` from the process environment. `VM_ALLOWED_RDP_SOURCE_IP` is optional. To configure the required credentials and optionally set the RDP source CIDR and default Azure location, dot-source the helper from your current PowerShell session:

```powershell
. .\loadvariables.ps1
```

Use the menu to enter the VM username and password. You may set an allowed RDP source as an IPv4 CIDR (for example, `203.0.113.10/32`) or leave it blank; when omitted, the template creates no inbound RDP allow rule. The password is entered as a secure prompt and is never displayed by the menu; however, it must be stored as plain text in the current process environment for Bicep to read it. Environment variables set in a child script do not persist in the calling shell, so use the dot-source form above when you need them for later commands in the same session.

The Windows 11 VM template defaults to `Standard_D2as_v5` (2 vCPUs, 8 GiB), a Windows 11-compatible size in the DASv5 quota family. Azure for Students quota limits vary by subscription and region; check both the regional vCPU quota and the Standard DASv5 Family quota before deploying. You can override `virtualMachineSize` in the `.bicepparam` file if another Windows 11-supported size has available quota.

## Deploy a template directly

Templates can also be deployed with Azure PowerShell, for example:

```powershell
New-AzResourceGroupDeployment `
  -ResourceGroupName "my-resource-group" `
  -TemplateFile ".\Storage\storage.bicep"
```

Supply template parameters as needed; see the `param` declarations in each `.bicep` file. Module paths are relative to their parent template, so keep the modules alongside the templates.

## Review before deploying

- Template defaults may generate resource names dynamically. Inspect the parameter values and resource names before deployment.
- `Storage/storage.bicep` enables blob public access on the storage account. Review and change this setting if public access is not intended.
- The `Prod` and `Dev` environment parameter affects selected SKU values in the templates. Confirm the resulting tier and expected costs before deploying.

## License

Distributed under the [MIT License](./LICENSE).
