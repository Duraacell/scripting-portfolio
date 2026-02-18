<#
.SYNOPSIS
    Grab TCP service banners from a target host and port.

.DESCRIPTION
    Connects to a TCP port on a target host, reads the initial service banner
    (if any), and displays it. Useful during OSCP labs for quick service
    identification without running a full Nmap scan.

    When to use: Identify services on open ports discovered during recon.

.PARAMETER Target
    The target host IP address or hostname.

.PARAMETER Port
    The target port number (1-65535).

.PARAMETER Timeout
    Connection timeout in seconds (default: 5).

.PARAMETER SendData
    Optional string to send after connecting (e.g., "HEAD / HTTP/1.0\r\n\r\n"
    for HTTP banners). If not specified, just reads whatever the server sends.

.EXAMPLE
    .\Get-ServiceBanner.ps1 -Target 10.10.10.1 -Port 22
    Reads the SSH banner from the target.

.EXAMPLE
    .\Get-ServiceBanner.ps1 -Target 10.10.10.1 -Port 80 -SendData "HEAD / HTTP/1.0`r`n`r`n"
    Sends an HTTP HEAD request and displays the response headers.

.EXAMPLE
    @(21, 22, 80, 443) | ForEach-Object { .\Get-ServiceBanner.ps1 -Target 10.10.10.1 -Port $_ }
    Grabs banners from multiple ports.

.NOTES
    Limitations:
    - Does not support TLS/SSL connections.
    - Read timeout is fixed after connection.
    - IPv4 only.

    Ethics:
    For authorized lab/CTF use only. Do not run against systems you do not
    own or have explicit written permission to test.

    Author:  Portfolio Owner
    Date:    2026-02-18
    License: MIT
#>

#Requires -Version 7.0

[CmdletBinding()]
param(
    [Parameter(Mandatory, HelpMessage = "Target host IP or hostname")]
    [ValidateNotNullOrEmpty()]
    [string]$Target,

    [Parameter(Mandatory, HelpMessage = "Target port number")]
    [ValidateRange(1, 65535)]
    [int]$Port,

    [Parameter(HelpMessage = "Connection timeout in seconds")]
    [ValidateRange(1, 30)]
    [int]$Timeout = 5,

    [Parameter(HelpMessage = "Data to send after connecting")]
    [string]$SendData
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-Banner {
    [CmdletBinding()]
    param(
        [string]$TargetHost,
        [int]$TargetPort,
        [int]$TimeoutSec,
        [string]$DataToSend
    )

    $client = $null
    $stream = $null

    try {
        $client = [System.Net.Sockets.TcpClient]::new()
        $client.ReceiveTimeout = $TimeoutSec * 1000
        $client.SendTimeout = $TimeoutSec * 1000

        Write-Verbose "[*] Connecting to ${TargetHost}:${TargetPort} (timeout: ${TimeoutSec}s)..."

        $connectTask = $client.ConnectAsync($TargetHost, $TargetPort)
        $completed = $connectTask.Wait([TimeSpan]::FromSeconds($TimeoutSec))

        if (-not $completed) {
            Write-Warning "[!] ${TargetHost}:${TargetPort} - TIMEOUT (no response within ${TimeoutSec}s)"
            return
        }

        if (-not $client.Connected) {
            Write-Warning "[-] ${TargetHost}:${TargetPort} - CLOSED"
            return
        }

        Write-Verbose "[+] Connected to ${TargetHost}:${TargetPort}"
        $stream = $client.GetStream()

        if ($DataToSend) {
            Write-Verbose "[*] Sending: $DataToSend"
            $sendBytes = [System.Text.Encoding]::ASCII.GetBytes($DataToSend)
            $stream.Write($sendBytes, 0, $sendBytes.Length)
            $stream.Flush()
        }

        Start-Sleep -Milliseconds 500

        $buffer = [byte[]]::new(4096)
        $banner = ""

        if ($stream.DataAvailable) {
            $bytesRead = $stream.Read($buffer, 0, $buffer.Length)
            if ($bytesRead -gt 0) {
                $banner = [System.Text.Encoding]::ASCII.GetString($buffer, 0, $bytesRead)
            }
        }
        else {
            Start-Sleep -Seconds 1
            if ($stream.DataAvailable) {
                $bytesRead = $stream.Read($buffer, 0, $buffer.Length)
                if ($bytesRead -gt 0) {
                    $banner = [System.Text.Encoding]::ASCII.GetString($buffer, 0, $bytesRead)
                }
            }
        }

        [PSCustomObject]@{
            Host   = $TargetHost
            Port   = $TargetPort
            Status = "Open"
            Banner = if ($banner) { $banner.Trim() } else { "(no banner received)" }
        }
    }
    catch [System.Net.Sockets.SocketException] {
        [PSCustomObject]@{
            Host   = $TargetHost
            Port   = $TargetPort
            Status = "Closed"
            Banner = $_.Exception.Message
        }
    }
    catch {
        Write-Error "Unexpected error: $_"
    }
    finally {
        if ($stream) { $stream.Dispose() }
        if ($client) { $client.Dispose() }
    }
}

$result = Get-Banner -TargetHost $Target -TargetPort $Port -TimeoutSec $Timeout -DataToSend $SendData
if ($result) {
    $result | Format-Table -AutoSize -Wrap
}
