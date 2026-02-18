# Adding a New Script

Personal checklist I follow every time I add a tool.

## 1. Create the subfolder

```
<language>/<tool-name>/
├── <tool-name>.<ext>
└── README.md
```

## 2. Use the header template

Copy from `<language>/templates/header.<ext>`. Fill in every field.

## 3. Write a README

Each tool README covers:

- **What it does** (one sentence)
- **When to use it** (which part of the OSCP workflow)
- **Usage** (copy-pasteable commands)
- **Example output**
- **Limitations**
- **Technical notes** (implementation details worth knowing)

## 4. Add tests (Python)

Put tests in `python/tests/test_<tool_name>.py` and run `uv run pytest`.

## 5. Lint before committing

```bash
# Bash
shellcheck bash/<tool>/<tool>.sh

# Python
cd python && uv run ruff check . && uv run black --check .

# C
make -C c clean all   # must compile with zero warnings
```

## 6. Update the parent README

Add the tool to the table in `<language>/README.md`.

## 7. Sanity check

- Does this tool only make sense in a lab/CTF context?
- Is the ethical disclaimer in the header?
- Would I be comfortable walking someone through this code in an interview?
