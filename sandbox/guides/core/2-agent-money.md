# A coding agent is about to lose the shop's cents

## Who's involved

- **Emma**, payments developer. Owns the payment service and works with a coding agent.
- **Coding agent**, an AI assistant that writes code. Knows only what it's told.

## What happened

Emma asks a coding agent to add refunds to the payment service. The code arrives in seconds, and the refund amount is a float64.

## How it usually goes wrong

A float64 can't hold most decimal amounts exactly, so totals drift by a cent. The team already settled this: money is stored as an int64. The agent wasn't in that meeting. If Emma misses one word in the diff, the bug ships.

## What ipso changes

The decision reaches the agent twice: first as an instruction it reads, then as a check on each edit, before the file is written.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules. It also writes the two edits that the agent will try.

```bash
cd "$(mktemp -d)"
cp -R /work/agents/. .
ipso compile
cat > edit-1.json <<JSON
{"hook_event_name":"PreToolUse","cwd":"$PWD","tool_name":"Write","tool_input":{"file_path":"services/refund.go","content":"package pay\n\nvar refund float64\n"}}
JSON
sed 's/float64/int64/' edit-1.json > edit-2.json
```

### Emma: see why the type matters

Add ten cents and twenty cents with floating-point numbers.

```bash
python3 -c "print(0.10 + 0.20)"
```

```text
0.30000000000000004
```

Not quite thirty cents. Add up enough payments and the total is wrong.

### Emma: give the agent the team's decisions

ipso writes the decisions into the instruction files that coding agents read. Then we open the one for Claude Code.

```bash
ipso rules generate
cat services/CLAUDE.md
```

```text
wrote services/CLAUDE.md
Money fields use int64, not float64.
```

Cursor, Copilot, Gemini and Kiro get their own file too. Emma doesn't have to paste the rule into every prompt.

### Coding agent: use the wrong type anyway

Agents can miss an instruction. The file edit-1.json holds the edit it's about to make, in the format that Claude Code sends to a hook.

```bash
ipso hook claude-code PreToolUse < edit-1.json | python3 -m json.tool
```

```text
"permissionDecision": "deny",
"permissionDecisionReason": "ipso: this edit violates a decision in force.\n- Money fields use int64 (money-is-int64), decision docs/decisions/0001-money-is-int64.md: services/refund.go: money is a float\nTo change a decision, use the decisions.propose tool."
```

The edit is refused, and refund.go was never written. The agent gets the reason and the decision behind it, so it can correct itself.

### Coding agent: try again with int64

The second edit is the same, with the right type.

```bash
ipso hook claude-code PreToolUse < edit-2.json
```

Silence means that ipso has no objection. The agent's own permission rules still apply.

### Coding agent: ask before writing

Agents that speak MCP can ask ipso first. This small script plays the agent: it asks which decisions apply to a file, then tests a change.

```bash
python3 mcp-demo.py
```

```text
decisions.applicable listed money-is-int64
checks.evaluate reported the float64 edit
```

Same decision, same answer, before a single line is written.

## What changed for the team

- **Emma** reviews how refunds work, not which number type they use.
- **Coding agent** gets the rule while it writes, not three review comments later.

## What ipso doesn't do here

The hook sees only the edits of an agent that runs it. A person can still write the file by hand, so CI stays the final gate.
