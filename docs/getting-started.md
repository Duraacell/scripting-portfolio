# Getting Started

Quick-start guide for setting up the development environment.

## Environment Options

| Environment | Best For | Notes |
|-------------|----------|-------|
| **macOS (host)** | Python/Bash development, editing | Install tools via Homebrew |
| **Kali Linux VM** | Running tools against lab targets | Full toolset pre-installed |

## macOS Setup

```bash
# Install Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Core tools
brew install python shellcheck gcc powershell

# uv (Python package manager)
curl -LsSf https://astral.sh/uv/install.sh | sh

# Clone and set up
git clone https://github.com/<YOUR_USERNAME>/scripting-portfolio.git
cd scripting-portfolio/python
uv sync
```

## Kali Linux Setup

Most tools are pre-installed on Kali. Just clone and go:

```bash
git clone https://github.com/<YOUR_USERNAME>/scripting-portfolio.git
cd scripting-portfolio

# Python setup
cd python && pip install uv && uv sync && cd ..

# C build
cd c && make all && cd ..
```

## Workflow

1. Pick a tool from [ROADMAP.md](../ROADMAP.md).
2. Create the subfolder: `<language>/<tool-name>/`.
3. Copy the header template from `<language>/templates/`.
4. Build, test, document.
5. Commit with a clear message: `feat(python): add http_probe status checker`.

## Commit Message Convention

```
<type>(<scope>): <short description>

Types: feat, fix, docs, refactor, test, chore
Scopes: bash, python, powershell, c, docs, repo
```
