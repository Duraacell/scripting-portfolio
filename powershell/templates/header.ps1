<#
.SYNOPSIS
    One-line summary of what this script does.

.DESCRIPTION
    Longer description of behavior, options, and use cases.

    When to use: Describe the OSCP/lab scenario where this is useful.

.PARAMETER Target
    The target host or IP address.

.PARAMETER Port
    The target port number.

.EXAMPLE
    .\Script-Name.ps1 -Target 10.10.10.1 -Port 80
    Connects to port 80 on the target and displays the result.

.EXAMPLE
    Get-Content hosts.txt | .\Script-Name.ps1 -Port 22
    Reads hosts from a file and checks each one.

.NOTES
    Limitations:
    - Does not support TLS/SSL connections.
    - Timeout is fixed at 5 seconds.

    Ethics:
    For authorized lab/CTF use only. Do not run against systems you do not
    own or have explicit written permission to test.

    Author:  Your Name
    Date:    YYYY-MM-DD
    License: MIT
#>

#Requires -Version 7.0
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# --- Script body goes here ---
