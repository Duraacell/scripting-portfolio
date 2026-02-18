# Contributing a New Script

Follow this checklist every time you add a tool to the portfolio.

## 1. Create the subfolder

```
<language>/<tool-name>/
├── <tool-name>.<ext>
└── README.md
```

## 2. Use the header template

Copy the template from `<language>/templates/header.<ext>` into the top of
your script. Fill in every field — this is what makes the repo look professional.

## 3. Write a README for the tool

Each tool README should include:

- **What it does** (one sentence)
- **When to use it** (OSCP lab scenario)
- **Usage** (copy-pasteable commands)
- **Example output** (or reference `examples/`)
- **Limitations**

## 4. Add tests (Python)

- Put tests in `python/tests/test_<tool_name>.py`
- Run `uv run pytest` and make sure everything passes.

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

Add your tool to the table in `<language>/README.md` and the root `README.md`
if it is a significant addition.

## 7. Ethical check

Before committing, ask yourself:
- Does this tool only work in a lab/CTF context?
- Is the disclaimer present in the header?
- Would you be comfortable showing this to an employer?

If yes to all three, ship it.
