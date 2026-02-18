# tcp_connect_check

Attempt a TCP connect to a host:port with a configurable timeout.
Reports whether the port is open, closed, or filtered (timeout).

## When to Use

Quick connectivity check during OSCP labs — verify that a target port is
reachable before running heavier tools like Nmap or Metasploit.

## Build

```bash
cd c/
make tcp_connect_check
# Binary lands in c/bin/tcp_connect_check
```

## Usage

```bash
./bin/tcp_connect_check -h 10.10.10.1 -p 80
./bin/tcp_connect_check -h 10.10.10.1 -p 22 -t 5
./bin/tcp_connect_check --host 10.10.10.1 --port 443 --timeout 3
```

## Example

```
$ ./bin/tcp_connect_check -h 127.0.0.1 -p 22
[+] 127.0.0.1:22 - OPEN (connected in 1ms)

$ ./bin/tcp_connect_check -h 10.10.10.1 -p 9999 -t 2
[!] 10.10.10.1:9999 - TIMEOUT (no response within 2s)
```

## What It Teaches

- BSD socket API: `socket()`, `connect()`, `select()`
- Non-blocking I/O with `fcntl()` and `O_NONBLOCK`
- `getopt_long` for CLI argument parsing in C
- `struct timeval` for elapsed-time measurement
- Error handling with `errno` and `strerror()`
- Makefile compilation with strict warning flags

## Limitations

- IPv4 only.
- Single host:port per invocation (not a port scanner).
- Uses TCP connect (full handshake); this is not a stealth technique.
