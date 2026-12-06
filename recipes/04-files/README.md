# 04 · Files

> **You want to** move files into the sandbox, add more mid-session, and download what the agent produces.

## Pick an interface

| Interface | What it shows | Run |
|---|---|---|
| [`sdk/`](sdk/) — Python SDK | Upload and mount files, add resources to a live session, download outputs | [`files.ipynb`](sdk/files.ipynb) |
| [`cli/`](cli/) — `ant` CLI | The same with `ant files` and `ant beta:sessions:resources` | [`files_cli.ipynb`](cli/files_cli.ipynb) |

Both notebooks reach the same result. Each one creates its own environment and agent, so you can run either without the other. How the interfaces differ is in [reference/interfaces.md](../../reference/interfaces.md).

## Before you run it

| | |
|---|---|
| **Setup** | [Start here](../../00-start-here/) — API key, virtual environment, and `ant` for the CLI notebook |
| **Cost** | A few cents |
| **Sample data** | [`sample-data/contracts/`](../../sample-data/contracts/) |
| **Builds on** | Familiarity with 01 helps; the recipe still creates everything it needs |

---

[← 03 · Tools and permissions](../03-tools-and-permissions/) · [All recipes](../../README.md#recipes) · [05 · Session control →](../05-session-control/)
