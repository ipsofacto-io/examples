# Agent guardrails example

Offline samples for `ipso rules`, `ipso hook`, and `ipso mcp`. No coding-agent session starts, and no network call is made.

- [`docs/decisions/0001-money-is-int64.md`](docs/decisions/0001-money-is-int64.md) blocks a `float64` money field through an `agent-edit` Rego check.
- [`hook-sim.sh`](hook-sim.sh) feeds documented `PreToolUse` events for Claude Code, Cursor, Codex, Copilot, and Kiro.
- [`mcp-demo.py`](mcp-demo.py) starts `ipso mcp` on stdio and calls `decisions.applicable` and `checks.evaluate`.
- [`e2e.sh`](e2e.sh) generates the rules files, runs the hook simulator, and runs the MCP client.

## Run locally

You need `ipso` 0.7.0 and Python 3 on `PATH`.

```bash
bash agents/e2e.sh
```
