# C Programs

Systems fundamentals — memory management, BSD sockets, and educational networking
labs written in C99.

## Standards

- Compiled with `-Wall -Wextra -Werror -pedantic -std=c99`.
- No memory leaks (validate with `valgrind` on Linux).
- Arguments parsed with `getopt_long`.
- Use the header template at [`templates/header.c`](templates/header.c) for every new program.

## Tools

| Program | Description | Tier |
|---------|-------------|------|
| [`tcp_connect_check`](tcp_connect_check/) | Attempt TCP connect to host:port with configurable timeout | 2 |

## Building

```bash
cd c/

# Build all programs
make all

# Build a specific program
make tcp_connect_check

# Clean build artifacts
make clean
```

## Running on macOS vs Linux

These programs use POSIX sockets and should compile on both macOS (Clang) and
Linux (GCC). The Makefile auto-detects the compiler. For full functionality
(e.g., `valgrind`), use your Kali VM.
