# Get-ServiceBanner.ps1

Grab TCP service banners from a target host and port.

## When to Use

During OSCP labs when you have a list of open ports and want to quickly
identify services without running a full Nmap scan. Useful for SSH, FTP,
SMTP, and HTTP banner grabbing.

## Usage

```powershell
# SSH banner
.\Get-ServiceBanner.ps1 -Target 10.10.10.1 -Port 22

# HTTP headers (send a HEAD request)
.\Get-ServiceBanner.ps1 -Target 10.10.10.1 -Port 80 -SendData "HEAD / HTTP/1.0`r`n`r`n"

# Multiple ports
@(21, 22, 80, 443) | ForEach-Object {
    .\Get-ServiceBanner.ps1 -Target 10.10.10.1 -Port $_
}

# Verbose output
.\Get-ServiceBanner.ps1 -Target 10.10.10.1 -Port 22 -Verbose

# Custom timeout
.\Get-ServiceBanner.ps1 -Target 10.10.10.1 -Port 80 -Timeout 10
```

## Example

```
$ pwsh ./Get-ServiceBanner.ps1 -Target 127.0.0.1 -Port 22

Host      Port Status Banner
----      ---- ------ ------
127.0.0.1   22 Open   SSH-2.0-OpenSSH_9.6
```

## Flags

| Parameter | Description | Default |
|-----------|-------------|---------|
| `-Target` | Host IP or hostname (required) | — |
| `-Port` | Port number 1-65535 (required) | — |
| `-Timeout` | Timeout in seconds | 5 |
| `-SendData` | Data to send after connecting | — |
| `-Verbose` | Show diagnostic messages | Off |

## Technical Notes

- `ConnectAsync().Wait(TimeSpan)` implements a proper connection timeout without blocking indefinitely
- Returns `[PSCustomObject]` so output is pipeline-friendly (`| Export-Csv`, `| Where-Object`, etc.)
- `try/finally` ensures the TCP client and stream are always disposed, even on errors
- Comment-based help means `Get-Help .\Get-ServiceBanner.ps1 -Full` works out of the box

## Limitations

- No TLS/SSL support (can't grab HTTPS banners).
- Some services require specific probe data to respond.
- IPv4 only.
