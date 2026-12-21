#!/usr/bin/env python3
"""Drive ipso mcp over stdio. No network and no coding-agent session."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def send(proc: subprocess.Popen[str], payload: dict) -> dict | None:
    assert proc.stdin is not None
    proc.stdin.write(json.dumps(payload) + "\n")
    proc.stdin.flush()
    if "id" not in payload:
        return None
    assert proc.stdout is not None
    line = proc.stdout.readline()
    if not line:
        raise SystemExit("ipso mcp closed stdout")
    return json.loads(line)


def main() -> int:
    proc = subprocess.Popen(
        ["ipso", "mcp"],
        cwd=ROOT,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
    )
    try:
        init = send(
            proc,
            {
                "jsonrpc": "2.0",
                "id": 1,
                "method": "initialize",
                "params": {
                    "protocolVersion": "2025-11-25",
                    "capabilities": {},
                    "clientInfo": {"name": "ipso-mcp-demo", "version": "1"},
                },
            },
        )
        if not init or "result" not in init:
            raise SystemExit(f"initialize failed: {init}")
        send(proc, {"jsonrpc": "2.0", "method": "notifications/initialized"})
        applicable = send(
            proc,
            {
                "jsonrpc": "2.0",
                "id": 2,
                "method": "tools/call",
                "params": {
                    "name": "decisions.applicable",
                    "arguments": {
                        "repo": "ipsofacto-io/examples",
                        "paths": ["services/pay.go"],
                    },
                },
            },
        )
        text = json.dumps(applicable)
        if "money-is-int64" not in text:
            raise SystemExit(f"decisions.applicable missed money-is-int64: {text}")
        denied = send(
            proc,
            {
                "jsonrpc": "2.0",
                "id": 3,
                "method": "tools/call",
                "params": {
                    "name": "checks.evaluate",
                    "arguments": {
                        "diff": "--- a/services/pay.go\n+++ b/services/pay.go\n@@ -1,3 +1,3 @@\n package pay\n \n-var amount int64\n+var amount float64\n"
                    },
                },
            },
        )
        denied_text = json.dumps(denied)
        if "float" not in denied_text and "blocked" not in denied_text:
            raise SystemExit(f"checks.evaluate missed the float edit: {denied_text}")
        print("decisions.applicable listed money-is-int64")
        print("checks.evaluate reported the float64 edit")
        return 0
    finally:
        if proc.stdin:
            proc.stdin.close()
        proc.kill()
        proc.wait(timeout=5)


if __name__ == "__main__":
    sys.exit(main())
