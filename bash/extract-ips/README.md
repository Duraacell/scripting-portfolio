# extract-ips.sh

Extract unique IPv4 addresses and domain names from text input.

## When to Use

During OSCP recon, you accumulate notes, scan logs, and tool output with IPs
and hostnames scattered throughout. This script pulls them into a clean,
deduplicated list you can feed into other tools.

## Usage

```bash
# From a file
./extract-ips.sh -f ../examples/sample-ips.txt

# From stdin (pipe)
cat recon-notes.txt | ./extract-ips.sh

# IPs only, sorted numerically
./extract-ips.sh -f input.txt -i -s

# Domains only, save to file
./extract-ips.sh -f input.txt -d -o domains.txt

# Verbose mode
./extract-ips.sh -f input.txt -v
```

## Example

```
$ ./extract-ips.sh -f ../../examples/sample-ips.txt -v
[*] Mode: all
[*] Reading from: ../../examples/sample-ips.txt
10.10.10.1
10.10.10.10
10.10.10.2
10.10.10.5
172.16.0.1
192.168.1.100
192.168.1.200
app.target.htb
dc01.corp.local
[*] Found 7 unique IP(s)
[*] Found 2 unique domain(s)
```

## Flags

| Flag | Description |
|------|-------------|
| `-f FILE` | Input file (default: stdin) |
| `-o FILE` | Output file (default: stdout) |
| `-i` | IPs only |
| `-d` | Domains only |
| `-s` | Sort numerically/alphabetically |
| `-v` | Verbose logging to stderr |
| `-h` | Help |
| `-V` | Version |

## What It Teaches

- `getopts` argument parsing in Bash
- Extended regex with `grep -oE`
- Pipeline composition (`sort`, `tee`, `wc`)
- `set -euo pipefail` for safe error handling
- Separating user output (stdout) from diagnostic messages (stderr)

## Limitations

- IPv4 only — no IPv6 support.
- Domain regex is heuristic; may produce false positives on version strings.
