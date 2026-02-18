# Bash Scripts

Linux automation, text parsing, and recon helpers written in Bash.

## Standards

- All scripts use `#!/usr/bin/env bash` and `set -euo pipefail`.
- Arguments are parsed with `getopts` (or `getopt` for long options).
- Every script passes **ShellCheck** with zero warnings.
- Use the header template at [`templates/header.sh`](templates/header.sh) for every new script.

## Tools

| Script | Description | Tier |
|--------|-------------|------|
| [`extract-ips.sh`](extract-ips/) | Extract unique IPs and domains from text input | 2 |

## Running ShellCheck

```bash
# Single file
shellcheck bash/extract-ips/extract-ips.sh

# All scripts in this folder
find bash/ -name '*.sh' -exec shellcheck {} +
```
