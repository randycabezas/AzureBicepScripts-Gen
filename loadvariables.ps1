<#
.SYNOPSIS
    Interactively configures environment variables used by the Azure Bicep scripts.

.DESCRIPTION
    Provides a console menu for setting or reviewing the required Windows VM
    administrator username and password, and the optional allowed RDP source
    IPv4 CIDR. Also allows setting an optional default Azure location. Values are
    stored in the current PowerShell process for Bicep's readEnvironmentVariable()
    function to use. The password is entered without being displayed, but must
    be stored as plain text in the process environment.

    Dot-source this script to keep the variables in the current PowerShell session
    and make them available to child processes. Running it normally sets variables
    only in the script's process, which ends when the script exits.

.EXAMPLE
    . .\loadvariables.ps1
    Opens the menu and keeps configured values in the current PowerShell session.

.EXAMPLE
    .\loadvariables.ps1
    Opens the menu in a child process. Values will not be available after it exits.
#>

[CmdletBinding()]
param ()

function Set-VmAdminPassword {
    while ($true) {
        $password = Read-Host 'Enter the VM administrator password' -AsSecureString
        if ($password.Length -lt 12 -or $password.Length -gt 123) {
            $password.Dispose()
            Write-Host 'The password must be between 12 and 123 characters.' -ForegroundColor Yellow
            continue
        }

        $confirmation = Read-Host 'Confirm the VM administrator password' -AsSecureString

        $passwordPointer = [IntPtr]::Zero
        $confirmationPointer = [IntPtr]::Zero
        try {
            $passwordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($password)
            $confirmationPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($confirmation)
            $plainPassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPointer)
            $confirmedPassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($confirmationPointer)

            if ($plainPassword -cne $confirmedPassword) {
                Write-Host 'Passwords did not match. Please try again.' -ForegroundColor Yellow
                continue
            }

            $env:VM_ADMIN_PASSWORD = $plainPassword
        }
        finally {
            if ($passwordPointer -ne [IntPtr]::Zero) {
                [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPointer)
            }
            if ($confirmationPointer -ne [IntPtr]::Zero) {
                [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($confirmationPointer)
            }
            $password.Dispose()
            $confirmation.Dispose()
        }

        Write-Host 'VM administrator password configured for this process.' -ForegroundColor Green
        return
    }
}

function Set-VmAdminUsername {
    while ($true) {
        $username = (Read-Host 'Enter the VM administrator username (1-20 characters)').Trim()
        if ([string]::IsNullOrWhiteSpace($username) -or $username.Length -gt 20) {
            Write-Host 'The username must be between 1 and 20 characters.' -ForegroundColor Yellow
            continue
        }

        $env:VM_ADMIN_USERNAME = $username
        Write-Host 'VM administrator username configured.' -ForegroundColor Green
        return
    }
}

function Test-Ipv4Cidr {
    param (
        [Parameter(Mandatory)]
        [AllowNull()]
        [AllowEmptyString()]
        [string]$Value
    )

    if ($Value -notmatch '^((?:\d{1,3}\.){3}\d{1,3})/(3[0-2]|[12]\d|[1-9]|0)$') {
        return $false
    }

    $address = $null
    return [System.Net.IPAddress]::TryParse($Matches[1], [ref]$address) -and
        $address.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork
}

function Set-AllowedRdpSourceIp {
    $sourceIp = (Read-Host 'Enter the allowed RDP source IPv4 CIDR (e.g. 203.0.113.10/32), or leave blank to disable the RDP rule').Trim()
    if ([string]::IsNullOrWhiteSpace($sourceIp)) {
        $env:VM_ALLOWED_RDP_SOURCE_IP = $null
        Write-Host 'RDP allow rule disabled; no source CIDR is configured.' -ForegroundColor Green
        return
    }

    if (-not (Test-Ipv4Cidr -Value $sourceIp)) {
        Write-Host 'Enter a valid IPv4 CIDR, such as 203.0.113.10/32.' -ForegroundColor Yellow
        return
    }

    $env:VM_ALLOWED_RDP_SOURCE_IP = $sourceIp
    Write-Host 'Allowed RDP source configured.' -ForegroundColor Green
}

function Set-AzureDefaultLocation {
    $currentLocation = if ($env:AZURE_DEFAULT_LOCATION) { $env:AZURE_DEFAULT_LOCATION } else { 'northcentralus' }
    $location = Read-Host "Enter the default Azure location (e.g. eastus, westus2) [$currentLocation]"

    if ([string]::IsNullOrWhiteSpace($location)) {
        if (-not $env:AZURE_DEFAULT_LOCATION) {
            $location = $currentLocation
        }
        else {
            Write-Host 'Location unchanged.' -ForegroundColor DarkGray
            return
        }
    }

    $location = $location.Trim()
    if ($location -match '\s') {
        Write-Host 'Enter a location name without spaces.' -ForegroundColor Yellow
        return
    }

    $env:AZURE_DEFAULT_LOCATION = $location
    Write-Host "Default Azure location set to '$env:AZURE_DEFAULT_LOCATION'." -ForegroundColor Green
}

function Show-Configuration {
    $usernameStatus = if ($env:VM_ADMIN_USERNAME) { $env:VM_ADMIN_USERNAME } else { 'Not configured' }
    $passwordStatus = if ($env:VM_ADMIN_PASSWORD) { 'Configured (value hidden)' } else { 'Not configured' }
    $rdpSourceStatus = if ($env:VM_ALLOWED_RDP_SOURCE_IP) { $env:VM_ALLOWED_RDP_SOURCE_IP } else { 'Not configured (RDP allow rule disabled)' }
    $locationStatus = if ($env:AZURE_DEFAULT_LOCATION) { $env:AZURE_DEFAULT_LOCATION } else { 'Not configured' }

    Write-Host ''
    Write-Host "  VM admin username : $usernameStatus"
    Write-Host "  VM admin password : $passwordStatus"
    Write-Host "  Allowed RDP CIDR  : $rdpSourceStatus"
    Write-Host "  Default location  : $locationStatus"
    Write-Host "  Scope             : Current PowerShell process"
}

function Test-RequiredConfiguration {
    $invalidSettings = @()

    if ([string]::IsNullOrWhiteSpace($env:VM_ADMIN_USERNAME) -or $env:VM_ADMIN_USERNAME.Length -gt 20) {
        $invalidSettings += 'VM administrator username (1-20 characters)'
    }

    if ([string]::IsNullOrEmpty($env:VM_ADMIN_PASSWORD) -or $env:VM_ADMIN_PASSWORD.Length -lt 12 -or $env:VM_ADMIN_PASSWORD.Length -gt 123) {
        $invalidSettings += 'VM administrator password (12-123 characters)'
    }

    return $invalidSettings
}

function Show-Menu {
    if (-not [Console]::IsInputRedirected -and -not [Console]::IsOutputRedirected) {
        Clear-Host
    }
    Write-Host '============================================================' -ForegroundColor DarkCyan
    Write-Host '          AZURE BICEP - ENVIRONMENT CONFIGURATION' -ForegroundColor Cyan
    Write-Host '============================================================' -ForegroundColor DarkCyan
    Show-Configuration
    Write-Host ''
    Write-Host '  [1] Set or change VM administrator username'
    Write-Host '  [2] Set or change VM administrator password'
    Write-Host '  [3] Set, change, or clear allowed RDP source CIDR (optional)'
    Write-Host '  [4] Set or change default Azure location (optional)'
    Write-Host '  [Q] Finish (username and password are required)'
    Write-Host ''
}

while ($true) {
    Show-Menu
    $choice = (Read-Host 'Choose an option').Trim()
    $invalidSettings = @()

    switch -Regex ($choice) {
        '^1$' { Set-VmAdminUsername }
        '^2$' { Set-VmAdminPassword }
        '^3$' { Set-AllowedRdpSourceIp }
        '^4$' { Set-AzureDefaultLocation }
        '^(q|quit)$' {
            $invalidSettings = @(Test-RequiredConfiguration)
            if ($invalidSettings.Count -gt 0) {
                Write-Host "`nConfigure or correct these required settings before continuing:" -ForegroundColor Yellow
                $invalidSettings | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
                break
            }

            Write-Host "`nConfiguration complete. Values remain available in this process." -ForegroundColor Green
            return
        }
        default {
            Write-Host 'Choose 1, 2, 3, 4, or Q.' -ForegroundColor Yellow
        }
    }

    if ($choice -notmatch '^(q|quit)$' -or $invalidSettings.Count -gt 0) {
        Write-Host ''
        [void](Read-Host 'Press Enter to return to the menu')
    }
}
 