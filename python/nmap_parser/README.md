# nmap_parser.py

Parse Nmap greppable (`-oG`) output into structured JSON or CSV.

## When to Use

After running `nmap -sV -oG scan.gnmap` against a lab subnet, use this to
convert the results into a format you can filter, pipe, or import into
spreadsheets and other tools.

## Usage

```bash
# Basic — JSON to stdout
python nmap_parser.py -f scan.gnmap

# CSV output to file
python nmap_parser.py -f scan.gnmap --format csv -o results.csv

# Filter by port
python nmap_parser.py -f scan.gnmap -p 80 -p 443

# Filter by service name
python nmap_parser.py -f scan.gnmap --service http

# Verbose mode
python nmap_parser.py -f scan.gnmap -v
```

## Example

```
$ python nmap_parser.py -f ../../examples/sample-nmap-greppable.txt -p 80
[
  {
    "host": "10.10.10.1",
    "ports": [
      {
        "port": 80,
        "protocol": "tcp",
        "state": "open",
        "service": "http",
        "version": "Apache httpd 2.4.52"
      }
    ]
  },
  {
    "host": "10.10.10.5",
    "ports": [
      {
        "port": 80,
        "protocol": "tcp",
        "state": "open",
        "service": "http",
        "version": "nginx 1.24.0"
      }
    ]
  }
]
```

## Flags

| Flag | Description |
|------|-------------|
| `-f FILE` | Nmap greppable file (required) |
| `--format` | `json` (default) or `csv` |
| `-o FILE` | Output file (default: stdout) |
| `-p PORT` | Filter by port (repeatable) |
| `--service` | Filter by service substring (repeatable) |
| `-v` | Verbose logging |

## Technical Notes

- Regex parses the 7-field Nmap greppable port format: `port/state/proto/owner/service/rpc/version`
- `@dataclass` models (`PortInfo`, `HostResult`) keep data structured and serializable
- Parsing, filtering, and formatting are separate functions — makes it easy to test and extend
- `argparse` with `action="append"` allows stacking multiple `--port` and `--service` filters

## Limitations

- Only handles greppable (`-oG`) format, not XML or normal output.
- Does not parse OS detection or NSE script results.
