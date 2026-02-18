# PowerShell Scripts

Windows enumeration, automation, and security utilities written in PowerShell 7+.

## Standards

- All scripts use `Set-StrictMode -Version Latest` and `$ErrorActionPreference = 'Stop'`.
- Functions use `[CmdletBinding()]` with comment-based help.
- Parameters use validation attributes (`[ValidateNotNullOrEmpty()]`, `[ValidateRange()]`, etc.).
- Use the header template at [`templates/header.ps1`](templates/header.ps1) for every new script.

## Tools

| Script | Description | Tier |
|--------|-------------|------|
| [`Get-ServiceBanner.ps1`](get-service-banner/) | Grab TCP service banners from target hosts | 2 |

## Running Scripts

```powershell
# Allow script execution (if not already set)
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned

# Run a script
./powershell/get-service-banner/Get-ServiceBanner.ps1 -Target 10.10.10.1 -Port 80
```
