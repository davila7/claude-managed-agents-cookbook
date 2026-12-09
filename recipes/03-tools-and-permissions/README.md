# 03 · Tools and permissions

> **You want to** have your own code take part in the agent's turn: run custom tools, approve or deny built-in tool calls, restrict web and network access, and keep the agent working while a slow tool runs.

## Pick an interface

| Interface | What it shows | Run |
|---|---|---|
| [`sdk/`](sdk/) — Python SDK | Custom tools, `permission_policy`, `stop_reason`, `allowed_domains`, limited networking, async tools ⚠️ beta | [`tools_and_permissions.ipynb`](sdk/tools_and_permissions.ipynb) |
| [`cli/`](cli/) — `ant` CLI | Tool and network config as reviewable diffs in `agent.md` and `environment.yaml`; updates through `ant apply` | [`tools_and_permissions_cli.ipynb`](cli/tools_and_permissions_cli.ipynb) |

Both notebooks reach the same result. Each one creates its own environment and agent, so you can run either without the other. How the interfaces differ is in [reference/interfaces.md](../../reference/interfaces.md).

## Before you run it

| | |
|---|---|
| **Setup** | [Start here](../../00-start-here/) — API key, virtual environment, and `ant` for the CLI notebook |
| **Cost** | A few cents |
| **Sample data** | — |
| **Builds on** | Familiarity with 01 helps; the recipe still creates everything it needs |

---

[← 02 · Multi-turn](../02-multi-turn/) · [All recipes](../../README.md#recipes) · [04 · Files →](../04-files/)
