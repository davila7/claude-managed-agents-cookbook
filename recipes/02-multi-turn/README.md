# 02 · Multi-turn

> **You want to** keep one session alive across several messages, with context preserved and live text previews.

## Pick an interface

| Interface | What it shows | Run |
|---|---|---|
| [`sdk/`](sdk/) — Python SDK | One reused session, a `chat()` helper, event deltas for live previews | [`multi_turn.ipynb`](sdk/multi_turn.ipynb) |
| [`cli/`](cli/) — `ant` CLI | The same reused session driven from the shell, parsing `ant`'s JSON stream | [`multi_turn_cli.ipynb`](cli/multi_turn_cli.ipynb) |

Both notebooks reach the same result. Each one creates its own environment and agent, so you can run either without the other. How the interfaces differ is in [reference/interfaces.md](../../reference/interfaces.md).

## Before you run it

| | |
|---|---|
| **Setup** | [Start here](../../00-start-here/) — API key, virtual environment, and `ant` for the CLI notebook |
| **Cost** | A few cents |
| **Sample data** | — |
| **Builds on** | Familiarity with 01 helps; the recipe still creates everything it needs |

---

[← 01 · Basics](../01-basics/) · [All recipes](../../README.md#recipes) · [03 · Tools and permissions →](../03-tools-and-permissions/)
