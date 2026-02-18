# Scripting Portfolio — OSCP Prep & Security Tooling

Hands-on scripts and utilities I'm building while working toward the OSCP.
Everything here is written for **authorized lab environments** — Hack The Box,
TryHackMe, and local VMs. The focus is on understanding how tools work under
the hood instead of just running someone else's scripts.

---

## About

I'm Daler — currently studying offensive security and working through the
OffSec PEN-200 material. This repo is where I build the tools I actually use
during labs and CTFs. Each script solves a real problem I ran into, and I
document what I learned along the way.

| Principle | |
|-----------|---|
| **Build it, don't just use it** | Writing my own nmap parser teaches more than piping to `grep` |
| **Document everything** | Future me (and anyone reading this) should be able to run it cold |
| **Stay in scope** | Lab/CTF use only — no weaponized malware, no real-world targeting |

---

## Repository Map

```
bash/           → Linux automation, text parsing, recon helpers
python/         → Network scripting, tool-output parsers, HTTP probes
powershell/     → Windows enumeration, automation, security utilities
c/              → Systems fundamentals — memory, sockets, educational labs
docs/           → Short writeups, methodology notes, screenshots
examples/       → Sample inputs/outputs for testing and demos
```

### Quick Links

| Language | Starter Tool | What It Teaches |
|----------|-------------|-----------------|
| Bash | [`extract-ips.sh`](bash/extract-ips/) | regex, `getopts`, pipelines, ShellCheck-clean code |
| Python | [`nmap_parser.py`](python/nmap_parser/) | greppable output parsing, argparse, JSON/CSV output, pytest |
| PowerShell | [`Get-ServiceBanner.ps1`](powershell/get-service-banner/) | TCP connections, parameter sets, structured output |
| C | [`tcp_connect_check.c`](c/tcp_connect_check/) | BSD sockets, `connect()` with timeout, Makefile builds |

---

## Getting Started

### Prerequisites

| Tool | Purpose | Install |
|------|---------|---------|
| **Python 3.11+** | Python scripts | `brew install python` / ships with Kali |
| **uv** | Fast Python package manager | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |
| **ShellCheck** | Bash linting | `brew install shellcheck` / `apt install shellcheck` |
| **GCC / Clang** | C compilation | Xcode CLI tools / `apt install build-essential` |
| **PowerShell** | PowerShell scripts | `brew install powershell` / ships with Windows |

### Clone & Setup

```bash
git clone https://github.com/Duraacell/scripting-portfolio.git
cd scripting-portfolio

# Python environment
cd python
uv sync          # creates .venv and installs deps
uv run pytest    # run tests
cd ..

# C programs
cd c
make all         # compile everything
cd ..
```

---

## Development Standards

- **Bash** — `set -euo pipefail`, ShellCheck clean, `getopts` for flags.
- **Python** — Type hints, `argparse`, formatted with **Black**, linted with **Ruff**, tested with **pytest**.
- **PowerShell** — `Set-StrictMode`, comment-based help, `[CmdletBinding()]` on all scripts.
- **C** — Compiled with `-Wall -Wextra -Werror -pedantic`, no memory leaks.
- **All scripts** — Standardized header comment block (see `templates/` in each language folder).

---

## Roadmap

See **[ROADMAP.md](ROADMAP.md)** for the three-tier learning plan:
Fundamentals → OSCP Helpers → Deeper Networking.

---

## Disclaimer

All tools in this repository are intended for **authorized security testing**
in controlled lab environments (Hack The Box, TryHackMe, personal VMs).
**Do not** use any script against systems you do not own or have explicit
written permission to test. Unauthorized access to computer systems is illegal.

The author assumes no liability for misuse.

---

## License

[MIT](LICENSE) — use freely, attribute kindly.
