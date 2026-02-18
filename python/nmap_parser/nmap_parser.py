#!/usr/bin/env python3
"""
Script:       nmap_parser.py
Description:  Parse Nmap greppable (-oG) output into structured JSON or CSV.

When to use:  After running an Nmap scan in an OSCP lab, convert the greppable
              output into JSON/CSV for further processing, filtering, or
              importing into other tools.

Usage:
    python nmap_parser.py -f scan.gnmap
    python nmap_parser.py -f scan.gnmap --format csv --output results.csv
    python nmap_parser.py -f scan.gnmap --port 80 --port 443
    python nmap_parser.py -f scan.gnmap --service http --format json

Example output (JSON):
    [
      {
        "host": "10.10.10.1",
        "ports": [
          {"port": 22, "state": "open", "protocol": "tcp",
           "service": "ssh", "version": "OpenSSH 8.9p1"}
        ]
      }
    ]

Limitations:
    - Only handles greppable (-oG) format, not XML.
    - Does not parse OS detection or script output.

Ethics:
    For authorized lab/CTF use only. Do not run against systems you do not
    own or have explicit written permission to test.

Author:       Portfolio Owner
Date:         2026-02-18
License:      MIT
"""

from __future__ import annotations

import argparse
import csv
import io
import json
import logging
import re
import sys
from dataclasses import asdict, dataclass
from pathlib import Path

logging.basicConfig(
    format="%(levelname)s: %(message)s",
    level=logging.WARNING,
)
log = logging.getLogger(__name__)

PORT_ENTRY_RE = re.compile(
    r"(\d+)/([a-z]+)/([a-z]+)/([^/]*)/([^/]*)/([^/]*)/([^/,]*)"
)


@dataclass
class PortInfo:
    port: int
    protocol: str
    state: str
    service: str
    version: str


@dataclass
class HostResult:
    host: str
    ports: list[PortInfo]


def parse_greppable_line(line: str) -> HostResult | None:
    """Parse a single 'Host:' line from Nmap greppable output."""
    if not line.startswith("Host:") or "Ports:" not in line:
        return None

    host_match = re.match(r"Host:\s+([\d.]+)", line)
    if not host_match:
        return None

    host = host_match.group(1)
    ports_section = line.split("Ports:")[1].split("Ignored")[0].strip()

    ports: list[PortInfo] = []
    for entry in ports_section.split(","):
        entry = entry.strip()
        match = PORT_ENTRY_RE.match(entry)
        if match:
            ports.append(
                PortInfo(
                    port=int(match.group(1)),
                    state=match.group(2),
                    protocol=match.group(3),
                    service=match.group(5).strip(),
                    version=match.group(7).strip(),
                )
            )

    if not ports:
        return None

    return HostResult(host=host, ports=ports)


def parse_greppable(content: str) -> list[HostResult]:
    """Parse full Nmap greppable output into a list of HostResults."""
    results: list[HostResult] = []
    for line in content.splitlines():
        parsed = parse_greppable_line(line)
        if parsed:
            results.append(parsed)
    return results


def filter_results(
    results: list[HostResult],
    ports: list[int] | None = None,
    services: list[str] | None = None,
) -> list[HostResult]:
    """Filter results by port numbers and/or service names."""
    if not ports and not services:
        return results

    filtered: list[HostResult] = []
    for host_result in results:
        matched_ports = []
        for p in host_result.ports:
            port_match = ports is None or p.port in ports
            svc_match = services is None or any(
                s.lower() in p.service.lower() for s in services
            )
            if port_match and svc_match:
                matched_ports.append(p)
        if matched_ports:
            filtered.append(HostResult(host=host_result.host, ports=matched_ports))

    return filtered


def format_json(results: list[HostResult]) -> str:
    """Serialize results to JSON."""
    return json.dumps([asdict(r) for r in results], indent=2)


def format_csv(results: list[HostResult]) -> str:
    """Serialize results to CSV."""
    output = io.StringIO()
    writer = csv.writer(output)
    writer.writerow(["host", "port", "protocol", "state", "service", "version"])
    for host_result in results:
        for p in host_result.ports:
            writer.writerow([
                host_result.host,
                p.port,
                p.protocol,
                p.state,
                p.service,
                p.version,
            ])
    return output.getvalue()


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Parse Nmap greppable output into JSON or CSV.",
        epilog="Example: python nmap_parser.py -f scan.gnmap --format json",
    )
    parser.add_argument(
        "-f",
        "--file",
        type=Path,
        required=True,
        help="Path to Nmap greppable (-oG) output file.",
    )
    parser.add_argument(
        "--format",
        choices=["json", "csv"],
        default="json",
        help="Output format (default: json).",
    )
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        default=None,
        help="Output file path (default: stdout).",
    )
    parser.add_argument(
        "-p",
        "--port",
        type=int,
        action="append",
        default=None,
        help="Filter by port number (can be repeated).",
    )
    parser.add_argument(
        "--service",
        action="append",
        default=None,
        help="Filter by service name substring (can be repeated).",
    )
    parser.add_argument(
        "-v",
        "--verbose",
        action="store_true",
        help="Enable verbose logging.",
    )
    return parser


def main(argv: list[str] | None = None) -> None:
    parser = build_parser()
    args = parser.parse_args(argv)

    if args.verbose:
        logging.getLogger().setLevel(logging.DEBUG)

    if not args.file.exists():
        log.error("File not found: %s", args.file)
        sys.exit(1)

    content = args.file.read_text(encoding="utf-8")
    log.debug("Read %d bytes from %s", len(content), args.file)

    results = parse_greppable(content)
    log.debug("Parsed %d host(s)", len(results))

    results = filter_results(results, ports=args.port, services=args.service)
    log.debug("After filtering: %d host(s)", len(results))

    if args.format == "json":
        output = format_json(results)
    else:
        output = format_csv(results)

    if args.output:
        args.output.write_text(output, encoding="utf-8")
        log.info("Written to %s", args.output)
    else:
        print(output)


if __name__ == "__main__":
    main()
