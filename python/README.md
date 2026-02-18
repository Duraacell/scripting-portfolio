# Python Scripts

Automation, network scripting, and tool-output parsers written in Python 3.11+.

## Standards

- Type hints on all function signatures.
- CLI via `argparse` with `--help`, `--verbose`, and `--output` where appropriate.
- Formatted with **Black**, linted with **Ruff**, tested with **pytest**.
- Use the header template at [`templates/header.py`](templates/header.py) for every new script.

## Tools

| Script | Description | Tier |
|--------|-------------|------|
| [`nmap_parser.py`](nmap_parser/) | Parse Nmap greppable (-oG) output into JSON or CSV | 2 |

## Setup

```bash
cd python/

# Install dependencies (creates .venv automatically)
uv sync

# Run tests
uv run pytest

# Lint & format
uv run ruff check .
uv run black --check .
```

## Adding a New Tool

1. Create `python/<tool_name>/<tool_name>.py`
2. Add a test at `python/tests/test_<tool_name>.py`
3. Add the header template, run `uv run pytest`, update this table.
