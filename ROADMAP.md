# Project Roadmap

Three-tier progression from fundamentals to OSCP-relevant tooling.
Check items off as you complete them.

---

## Tier 1 — Fundamentals

> Build confidence with core language features before touching the network stack.

- [ ] **Bash: File & text parsing** — read log files, extract fields with `awk`/`grep`/`sed`
- [ ] **Bash: Argument handling** — `getopts` flags, input validation, help text
- [ ] **Bash: Error handling** — `set -euo pipefail`, trap cleanup, exit codes
- [ ] **Python: CLI scaffolding** — `argparse` with subcommands, `--verbose`/`--output` flags
- [ ] **Python: File I/O** — read/write CSV, JSON, plain text; handle encoding
- [ ] **Python: Error handling** — custom exceptions, logging module, structured output
- [ ] **PowerShell: Parameter handling** — `[CmdletBinding()]`, parameter sets, validation attributes
- [ ] **PowerShell: Object pipeline** — custom objects, `Format-Table`, `Export-Csv`
- [ ] **C: Pointers & memory** — manual allocation, string manipulation, valgrind clean
- [ ] **C: File I/O** — `fopen`/`fread`/`fwrite`, argument parsing with `getopt_long`
- [ ] **C: Build tooling** — Makefile targets, compiler flags, debug vs release builds

---

## Tier 2 — OSCP Helpers

> Practical utilities you would actually use during an OSCP lab or CTF.

- [ ] **Nmap output parser** — greppable/XML → JSON/CSV with filtering (Python) *(starter included)*
- [ ] **IP/domain extractor** — pull IPs and hostnames from messy text (Bash) *(starter included)*
- [ ] **TCP connect checker** — verify port reachability with timeout (C) *(starter included)*
- [ ] **Service banner grabber** — connect and read banners via TCP (PowerShell) *(starter included)*
- [ ] **HTTP status prober** — check status codes for a URL list, follow redirects, timeout handling (Python)
- [ ] **Wordlist manipulator** — merge, dedup, apply rules (append numbers, leet speak) (Bash/Python)
- [ ] **Subnet calculator** — CIDR → host list, validate ranges (Python)
- [ ] **Recon notes generator** — run common commands, save structured output (Bash)
- [ ] **Windows enumeration script** — system info, users, services, scheduled tasks (PowerShell)
- [ ] **Simple directory buster** — HTTP brute-force paths from wordlist with threading (Python)

---

## Tier 3 — Deeper Networking

> Strengthen your understanding of protocols, concurrency, and production patterns.

- [ ] **TCP client/server lab** — echo server, multi-client with `select()`/`poll()` (C)
- [ ] **UDP client/server lab** — DNS-style request/response, packet structure (C)
- [ ] **Async HTTP scanner** — `asyncio` + `aiohttp`, rate limiting, structured logging (Python)
- [ ] **Concurrent port scanner** — threading or multiprocessing with progress bars (Python)
- [ ] **Reverse shell lab** — educational bind/reverse shell in C (local VM only, documented)
- [ ] **Packet crafter** — build raw TCP/UDP packets with `scapy`, observe in Wireshark (Python)
- [ ] **Log parser pipeline** — stream logs, detect patterns, alert (Bash + Python)
- [ ] **Structured logging library** — reusable JSON logger for all Python tools (Python)
- [ ] **PowerShell remoting lab** — WinRM enumeration and command execution (PowerShell)
- [ ] **Rate-limited scanner** — token bucket or leaky bucket implementation (Python/C)

---

## How to Use This Roadmap

1. Pick a tier that matches your current comfort level.
2. Choose one item, build it, write tests, document it.
3. Check it off, commit, move to the next.
4. Each completed tool gets its own subfolder with a README.
