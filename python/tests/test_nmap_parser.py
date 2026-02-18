"""Tests for nmap_parser module."""

from __future__ import annotations

import json

from nmap_parser.nmap_parser import (
    HostResult,
    PortInfo,
    filter_results,
    format_csv,
    format_json,
    parse_greppable,
    parse_greppable_line,
)

SAMPLE_LINE = (
    "Host: 10.10.10.1 ()\tPorts: "
    "22/open/tcp//ssh//OpenSSH 8.9p1/, "
    "80/open/tcp//http//Apache httpd 2.4.52/\t"
    "Ignored State: closed (998)"
)

SAMPLE_GNMAP = """\
# Nmap 7.94SVN scan initiated as: nmap -sV -oG scan.gnmap 10.10.10.0/28
Host: 10.10.10.1 ()\tStatus: Up
Host: 10.10.10.1 ()\tPorts: 22/open/tcp//ssh//OpenSSH 8.9p1/, 80/open/tcp//http//Apache httpd 2.4.52/\tIgnored State: closed (998)
Host: 10.10.10.2 ()\tStatus: Up
Host: 10.10.10.2 ()\tPorts: 21/open/tcp//ftp//vsftpd 3.0.5/, 3306/open/tcp//mysql//MySQL 8.0.32/\tIgnored State: closed (998)
# Nmap done -- 2 IP addresses (2 hosts up) scanned in 12.34 seconds
"""


class TestParseGreppableLine:
    def test_valid_line(self) -> None:
        result = parse_greppable_line(SAMPLE_LINE)
        assert result is not None
        assert result.host == "10.10.10.1"
        assert len(result.ports) == 2

    def test_port_fields(self) -> None:
        result = parse_greppable_line(SAMPLE_LINE)
        assert result is not None
        ssh = result.ports[0]
        assert ssh.port == 22
        assert ssh.protocol == "tcp"
        assert ssh.state == "open"
        assert ssh.service == "ssh"
        assert "OpenSSH" in ssh.version

    def test_comment_line_returns_none(self) -> None:
        assert parse_greppable_line("# Nmap done") is None

    def test_status_line_returns_none(self) -> None:
        assert parse_greppable_line("Host: 10.10.10.1 ()\tStatus: Up") is None

    def test_empty_line_returns_none(self) -> None:
        assert parse_greppable_line("") is None


class TestParseGreppable:
    def test_parses_multiple_hosts(self) -> None:
        results = parse_greppable(SAMPLE_GNMAP)
        assert len(results) == 2

    def test_host_ips(self) -> None:
        results = parse_greppable(SAMPLE_GNMAP)
        hosts = [r.host for r in results]
        assert "10.10.10.1" in hosts
        assert "10.10.10.2" in hosts

    def test_port_count(self) -> None:
        results = parse_greppable(SAMPLE_GNMAP)
        host1 = next(r for r in results if r.host == "10.10.10.1")
        host2 = next(r for r in results if r.host == "10.10.10.2")
        assert len(host1.ports) == 2
        assert len(host2.ports) == 2


class TestFilterResults:
    def setup_method(self) -> None:
        self.results = parse_greppable(SAMPLE_GNMAP)

    def test_filter_by_port(self) -> None:
        filtered = filter_results(self.results, ports=[22])
        assert len(filtered) == 1
        assert filtered[0].host == "10.10.10.1"
        assert all(p.port == 22 for p in filtered[0].ports)

    def test_filter_by_service(self) -> None:
        filtered = filter_results(self.results, services=["mysql"])
        assert len(filtered) == 1
        assert filtered[0].host == "10.10.10.2"

    def test_no_filter_returns_all(self) -> None:
        filtered = filter_results(self.results)
        assert len(filtered) == 2

    def test_filter_no_match(self) -> None:
        filtered = filter_results(self.results, ports=[9999])
        assert len(filtered) == 0


class TestFormatJson:
    def test_valid_json(self) -> None:
        results = parse_greppable(SAMPLE_GNMAP)
        output = format_json(results)
        data = json.loads(output)
        assert isinstance(data, list)
        assert len(data) == 2

    def test_json_structure(self) -> None:
        results = parse_greppable(SAMPLE_GNMAP)
        output = format_json(results)
        data = json.loads(output)
        assert "host" in data[0]
        assert "ports" in data[0]
        assert "port" in data[0]["ports"][0]


class TestFormatCsv:
    def test_csv_header(self) -> None:
        results = parse_greppable(SAMPLE_GNMAP)
        output = format_csv(results)
        first_line = output.splitlines()[0]
        assert "host" in first_line
        assert "port" in first_line
        assert "service" in first_line

    def test_csv_row_count(self) -> None:
        results = parse_greppable(SAMPLE_GNMAP)
        output = format_csv(results)
        lines = [ln for ln in output.splitlines() if ln.strip()]
        # 1 header + 4 port rows (2 per host)
        assert len(lines) == 5
