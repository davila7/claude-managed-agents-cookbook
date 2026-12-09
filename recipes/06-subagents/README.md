# 06 · Subagents

> **You want to** have a lead agent delegate to specialist subagents, each working in its own session thread, or give an agent an advisor for a second opinion mid-turn.

## Pick an interface

| Interface | What it shows | Run |
|---|---|---|
| [`sdk/`](sdk/) — Python SDK | The `multiagent` block, predefined subagents, per-thread events, an advisor | [`subagents.ipynb`](sdk/subagents.ipynb) |
| [`cli/`](cli/) — `ant` CLI | Subagents referenced by file path in `agent.md`, `ant beta:sessions:threads`, an advisor in the frontmatter | [`subagents_cli.ipynb`](cli/subagents_cli.ipynb) |

Both notebooks reach the same result. Each one creates its own environment and agent, so you can run either without the other. How the interfaces differ is in [reference/interfaces.md](../../reference/interfaces.md).

## Before you run it

| | |
|---|---|
| **Setup** | [Start here](../../00-start-here/) — API key, virtual environment, and `ant` for the CLI notebook |
| **Cost** | Several agents run; the session budget caps it at $3. The advisor section adds a few cents |
| **Sample data** | [`sample-data/contracts/`](../../sample-data/contracts/) |
| **Builds on** | Familiarity with 03, 04 helps; the recipe still creates everything it needs |

---

[← 05 · Session control](../05-session-control/) · [All recipes](../../README.md#recipes) · [07 · Dynamic workflows →](../07-dynamic-workflows/)
