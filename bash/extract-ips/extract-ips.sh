#!/usr/bin/env bash
# ============================================================================
# Script:       extract-ips.sh
# Description:  Extract unique IPv4 addresses and domain names from text input.
#
# When to use:  During OSCP recon — pull IPs and hostnames out of messy notes,
#               scan output, or log files to build a clean target list.
#
# Usage:
#   ./extract-ips.sh -f input.txt
#   ./extract-ips.sh -f input.txt -o targets.txt
#   cat scan.log | ./extract-ips.sh
#   ./extract-ips.sh -f input.txt -d          # domains only
#   ./extract-ips.sh -f input.txt -i          # IPs only
#
# Example output:
#   10.10.10.1
#   10.10.10.2
#   10.10.10.5
#   app.target.htb
#   dc01.corp.local
#
# Limitations:
#   - IPv4 only (no IPv6 support).
#   - Domain extraction uses a simple heuristic; may catch false positives.
#   - Does not validate that IPs/domains are reachable.
#
# Ethics:
#   For authorized lab/CTF use only. Do not run against systems you do not
#   own or have explicit written permission to test.
#
# Author:       Portfolio Owner
# Date:         2026-02-18
# License:      MIT
# ============================================================================
set -euo pipefail

VERSION="1.0.0"

# Regex for IPv4 — match X.X.X.X where each octet is 0-255.
# Anchored with word boundaries via grep -oP or grep -oE fallback.
IPV4_REGEX='(([0-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-5])\.){3}([0-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-5])'

# Regex for hostnames (simple: alphanumeric + hyphens + at least one dot)
DOMAIN_REGEX='[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+\.[a-zA-Z]{2,}'

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Extract unique IPv4 addresses and/or domain names from text.

Options:
  -f FILE   Input file (default: stdin)
  -o FILE   Output file (default: stdout)
  -i        Extract IPs only
  -d        Extract domains only
  -s        Sort output numerically (IPs) or alphabetically (domains)
  -v        Verbose mode
  -h        Show this help message
  -V        Show version

Examples:
  $(basename "$0") -f recon-notes.txt
  cat scan.log | $(basename "$0") -i -s
  $(basename "$0") -f input.txt -o targets.txt
EOF
}

log() {
    if [[ "${VERBOSE:-0}" -eq 1 ]]; then
        echo "[*] $*" >&2
    fi
}

INPUT=""
OUTPUT=""
MODE="all"  # all | ips | domains
SORT=0
VERBOSE=0

while getopts ":f:o:idsvhV" opt; do
    case "${opt}" in
        f) INPUT="${OPTARG}" ;;
        o) OUTPUT="${OPTARG}" ;;
        i) MODE="ips" ;;
        d) MODE="domains" ;;
        s) SORT=1 ;;
        v) VERBOSE=1 ;;
        h) usage; exit 0 ;;
        V) echo "extract-ips.sh v${VERSION}"; exit 0 ;;
        :) echo "Error: -${OPTARG} requires an argument." >&2; exit 1 ;;
        *) echo "Error: Unknown option -${OPTARG}" >&2; usage >&2; exit 1 ;;
    esac
done

if [[ -n "${INPUT}" && ! -f "${INPUT}" ]]; then
    echo "Error: File not found: ${INPUT}" >&2
    exit 1
fi

read_input() {
    if [[ -n "${INPUT}" ]]; then
        cat "${INPUT}"
    else
        cat
    fi
}

extract_ips() {
    grep -oE "${IPV4_REGEX}" | sort -u
}

extract_domains() {
    grep -oE "${DOMAIN_REGEX}" | sort -u
}

sort_output() {
    if [[ "${SORT}" -eq 1 ]]; then
        sort -t. -k1,1n -k2,2n -k3,3n -k4,4n 2>/dev/null || sort
    else
        cat
    fi
}

write_output() {
    if [[ -n "${OUTPUT}" ]]; then
        tee "${OUTPUT}" > /dev/null
        log "Output written to ${OUTPUT}"
    else
        cat
    fi
}

log "Mode: ${MODE}"
[[ -n "${INPUT}" ]] && log "Reading from: ${INPUT}" || log "Reading from: stdin"

CONTENT=$(read_input)

{
    if [[ "${MODE}" == "ips" || "${MODE}" == "all" ]]; then
        FOUND_IPS=$(echo "${CONTENT}" | extract_ips || true)
        if [[ -n "${FOUND_IPS}" ]]; then
            echo "${FOUND_IPS}"
            COUNT=$(echo "${FOUND_IPS}" | wc -l | tr -d ' ')
            log "Found ${COUNT} unique IP(s)"
        fi
    fi

    if [[ "${MODE}" == "domains" || "${MODE}" == "all" ]]; then
        FOUND_DOMAINS=$(echo "${CONTENT}" | extract_domains || true)
        if [[ -n "${FOUND_DOMAINS}" ]]; then
            echo "${FOUND_DOMAINS}"
            COUNT=$(echo "${FOUND_DOMAINS}" | wc -l | tr -d ' ')
            log "Found ${COUNT} unique domain(s)"
        fi
    fi
} | sort -u | sort_output | write_output
