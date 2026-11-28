# Azure Bicep Scripts

A collection of Azure Bicep templates and a PowerShell helper for deploying templates to an Azure resource group. These scripts are intended for learning and experimentation; review each template and its parameters before deploying it to a subscription.

## Contents

| Path | Description |
| --- | --- |
| `loadbicep.ps1` | Interactive PowerShell deployment helper. Selects a resource group and Bicep or ARM JSON template, validates it, and requests confirmation before deployment. |
| `loadvariables.ps1` | Console menu for setting required Windows VM inputs (administrator username and password), an optional allowed RDP source CIDR, and optional default Azure location. |
| `Storage/storage.bicep` | Creates a StorageV2 account and deploys a blob service and container through `Storage/Modules/container.bicep`. |
| `Storage/Modules/fileshare.bicep` | Standalone Module that can be used inside a main bicep or run alone using parameters needed like Storage account and File Share name. |
| `Web/webApp.bicep` | Creates a storage account and deploys an App Service through `Web/Modules/appService.bicep`. |
| `LICENSE` | MIT License. |

## Prerequisites

- An Azure subscription and permission to deploy resources to the target resource group.
- PowerShell with the Azure PowerShell modules installed and an authenticated Azure context. The loader checks for `Az.Accounts` and uses Azure resource-management cmdlets.
- The Bicep tooling required by your Azure deployment workflow.

## Deploy with the PowerShell helper

See github https://github.com/randycabezas/AzurePowershellTemplates for latest version of this template.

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

Other supported parameters include `TenantId`, `Location`, `EnvironmentTag`, and `Force`. `-Force` skips the helper's deployment confirmation prompt. `-WhatIf` can be used to preview the deployment action supported by the script.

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
