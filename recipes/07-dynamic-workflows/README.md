# 07 · Dynamic workflows

> **You want to** let the agent write a workflow that runs many agents in phases, and follow the run to the end.

## Pick an interface

| Interface | What it shows | Run |
|---|---|---|
| [`sdk/`](sdk/) — Python SDK | Workflows enabled in `multiagent`, workflow-run events, per-thread cost | [`dynamic_workflows.ipynb`](sdk/dynamic_workflows.ipynb) |
| [`cli/`](cli/) — `ant` CLI | Workflows enabled in `agent.md`, the run followed from the shell | [`dynamic_workflows_cli.ipynb`](cli/dynamic_workflows_cli.ipynb) |

Both notebooks reach the same result. Each one creates its own environment and agent, so you can run either without the other. How the interfaces differ is in [reference/interfaces.md](../../reference/interfaces.md).

## Before you run it

| | |
|---|---|
| **Setup** | [Start here](../../00-start-here/) — API key, virtual environment, and `ant` for the CLI notebook |
| **Cost** | Many agents run; the session budget caps it at $5 |
| **Sample data** | [`sample-data/contracts/`](../../sample-data/contracts/) |
| **Builds on** | Familiarity with 06 helps; the recipe still creates everything it needs |

---

[← 06 · Subagents](../06-subagents/) · [All recipes](../../README.md#recipes) · [09 · Terraform basics →](../09-terraform-basics/)
