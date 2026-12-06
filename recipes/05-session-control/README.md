# 05 · Session control

> **You want to** stay in control of a running session: cap its spend, steer it, interrupt it, reconnect, and resume at the cap.

## Pick an interface

| Interface | What it shows | Run |
|---|---|---|
| [`sdk/`](sdk/) — Python SDK | Budgets and usage, `system.message`, interrupt + redirect, reconnect without missing events | [`session_control.ipynb`](sdk/session_control.ipynb) |
| [`cli/`](cli/) — `ant` CLI | The same with `ant beta:sessions update / retrieve / archive` and `events list` | [`session_control_cli.ipynb`](cli/session_control_cli.ipynb) |

Both notebooks reach the same result. Each one creates its own environment and agent, so you can run either without the other. How the interfaces differ is in [reference/interfaces.md](../../reference/interfaces.md).

## Before you run it

| | |
|---|---|
| **Setup** | [Start here](../../00-start-here/) — API key, virtual environment, and `ant` for the CLI notebook |
| **Cost** | A few cents |
| **Sample data** | — |
| **Builds on** | Familiarity with 01, 02 helps; the recipe still creates everything it needs |

---

[← 04 · Files](../04-files/) · [All recipes](../../README.md#recipes) · [06 · Subagents →](../06-subagents/)
