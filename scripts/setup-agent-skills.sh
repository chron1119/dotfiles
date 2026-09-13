#!/bin/sh

set -eu

SCRIPT_DIR=$(
    CDPATH= cd -P "$(dirname "$0")" >/dev/null 2>&1
    pwd
)

PYTHON_SCRIPT="$SCRIPT_DIR/setup-agent-skills.py"

if command -v python3 >/dev/null 2>&1; then
    PYTHON=python3
elif command -v python >/dev/null 2>&1; then
    PYTHON=python
else
    echo "error: Python 3 was not found." >&2
    exit 127
fi

exec "$PYTHON" "$PYTHON_SCRIPT" "$@"