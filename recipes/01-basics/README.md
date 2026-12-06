# 01 · Basics

> **You want to** run one agent end to end: create an environment and an agent, start a session, send a message and read the stream.

## Pick an interface

| Interface | What it shows | Run |
|---|---|---|
| [`sdk/`](sdk/) — Python SDK | Create the environment and agent with `client.beta.*`, stream-first event loop | [`hello_world.ipynb`](sdk/hello_world.ipynb) |
| [`cli/`](cli/) — `ant` CLI | The same flow with `environment.yaml` + `agent.md` reconciled by `ant apply`, and `ant` install and auth | [`hello_world_cli.ipynb`](cli/hello_world_cli.ipynb) |

Both notebooks reach the same result. Each one creates its own environment and agent, so you can run either without the other. How the interfaces differ is in [reference/interfaces.md](../../reference/interfaces.md).

## Before you run it

| | |
|---|---|
| **Setup** | [Start here](../../00-start-here/) — API key, virtual environment, and `ant` for the CLI notebook |
| **Cost** | A few cents |
| **Sample data** | — |
| **Builds on** | Nothing; start here |

---

[← Start here](../../00-start-here/) · [All recipes](../../README.md#recipes) · [02 · Multi-turn →](../02-multi-turn/)
