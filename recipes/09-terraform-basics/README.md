# 09 · Terraform basics

> **You want to** define an environment and an agent in Terraform, apply them, and run a session against them with the Python SDK.

## Pick an interface

| Interface | What it shows | Run |
|---|---|---|
| [`terraform/`](terraform/) — Terraform ⚠️ beta | `main.tf` with the provider, an environment and an agent; `init`, `plan`, `apply`, outputs, a new agent version, `destroy` | [`terraform_basics.ipynb`](terraform/terraform_basics.ipynb) |

There is no `sdk/` or `cli/` folder here: creating the same agent with SDK calls or with `ant apply` is recipe [01 · Basics](../01-basics/). Terraform defines the agent and the environment, and the notebook runs the session with the SDK, because sessions aren't Terraform resources. How the interfaces differ is in [reference/interfaces.md](../../reference/interfaces.md).

## Before you run it

| | |
|---|---|
| **Setup** | [Start here](../../00-start-here/), plus Terraform 1.11 or later and `TF_VAR_organization_id` in the root `.env` |
| **Cost** | A few cents: one short session. Defining the agent and environment runs no model |
| **Sample data** | — |
| **Builds on** | Familiarity with 01 helps; the recipe still creates everything it needs |

---

[← 07 · Dynamic workflows](../07-dynamic-workflows/) · [All recipes](../../README.md#recipes) · [Reference →](../../reference/)
