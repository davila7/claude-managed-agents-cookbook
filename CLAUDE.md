# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

A cookbook of runnable recipes for Claude Managed Agents. Each recipe answers one "how do I…" question and runs on its own. It is a cookbook, not a course: no required reading order, no exercises or review questions. Notebooks are executed cell by cell with explanations between code sections.

## Structure convention

```
00-start-here/   setup, core concepts, conventions (said once, linked from recipes)
recipes/         NN-<topic>/README.md + one subfolder per interface
reference/       lookup only: interfaces side by side, troubleshooting
sample-data/     fictitious datasets shared by recipes
docs/            PDF guides
```

- One content type per page: `recipes/` are runnable how-tos, `reference/` is lookup with no narrative, `00-start-here/` holds setup and concepts. Link between them instead of repeating.
- **A recipe is `recipes/NN-topic/`** with a short `README.md` (what it solves, an interface table, cost, sample data, navigation line) and one subfolder per **interface**. Each interface folder is self-contained: its own `README.md`, notebook and config files.
- **Interfaces**, authored in this order, each only where it has something to teach:
  - `sdk/`: Python SDK notebook. Every recipe that runs sessions has it.
  - `cli/`: the same flow with the `ant` CLI (version-controlled `environment.yaml` + `agent.md` reconciled with `ant apply --yes --lock-file claude-lock.json`, stream-first from the shell). Its README links back to `../sdk/` and mirrors its concepts.
  - `terraform/`: `main.tf` plus a notebook that runs `terraform` through a small `tf()` subprocess helper, reads `terraform output -json` and runs the session with the SDK (precedent: `recipes/09-terraform-basics/terraform/`). Create resources with `deletion_protection = false` so the notebook's final `terraform destroy` works in one step. Terraform only defines resources (agents, environments, vaults, skills, deployments); sessions are not Terraform resources. So it belongs in the Deploy recipes (Part V), and in an earlier recipe only if the HCL itself is the point.
  - `opentofu/`: a variant of `terraform/`, not a fourth interface. Same HCL as `../terraform/main.tf`, with the resources named for OpenTofu so they are distinguishable in the Console. The notebook is standalone: it walks through the flow with `tofu` and does not compare itself with Terraform; differences between the two tools go in the folder's `README.md` and in `reference/interfaces.md`, run with `tofu` through a `tofu()` helper (precedent: `recipes/09-terraform-basics/opentofu/`). It needs its own folder because `.terraform.lock.hcl` names the registry (`registry.opentofu.org/...`) and `tofu init` replaces Terraform's entry. Add it only where the OpenTofu behavior differs enough to show, and say what was verified and with which version: Anthropic's provider docs name Terraform only, and `tofu init` skips the provider signature check.
- **Platforms** are a second dimension, used only in the Deploy recipes: one subfolder per platform (`terraform/aws/`, `terraform/google-cloud/`, `vercel/`, …). A platform either hosts the agent (Claude API, AWS, Google Cloud, Bedrock) or hosts the app that talks to it (Vercel, Cloudflare, Azure). Add a platform only when the official docs back it, and keep the Platforms table in the root `README.md` in sync.
- **Parts** (I Core flow, II Capabilities, III Control, IV Orchestration, V Deploy) exist only as groupings in the root `README.md` table. Folders stay flat and numbered under `recipes/`, so a recipe can change part without moving.
- CLI notebooks run `ant` through `subprocess` for streaming (`--format json`, parsed per top-level `}`; `jsonl` buffers when piped) and set `TERM=dumb` in the setup cell
- Shared datasets live in `sample-data/` (e.g. `sample-data/contracts/`, used by recipes 04, 06, 07). From an interface folder the path is `../../../sample-data/`.
- A single `.env` at the **project root** is shared by all notebooks. Never put `.env` inside a subfolder.

## Environment setup

```bash
cp .env.example .env   # then add ANTHROPIC_API_KEY
pip install "anthropic>=2.19" python-dotenv jupyter
brew install anthropics/tap/ant   # cli/ notebooks need ant >= 1.40 (`ant apply`)
# terraform/ notebooks need Terraform >= 1.11 and TF_VAR_organization_id in .env
# opentofu/ notebooks need OpenTofu >= 1.11 (`tofu`) and the same variable
```

Notebooks install their own deps in the first cell via `%pip install -q ...`.

## Key patterns enforced across all notebooks

- **stream-first**: always open `client.beta.sessions.events.stream(session_id)` before calling `events.send()` — missing events otherwise
- **create once, reuse IDs**: `environments.create()` and `agents.create()` are setup steps, not per-run steps; production code would persist these IDs
- **version pinning**: sessions reference `agent.id` + `agent.version` explicitly
- **termination check**: event loops break on `session.status_terminated`, and on `session.status_idle` only when its `stop_reason` says the turn is over (`end_turn`); `requires_action` means the client must answer (tool result / confirmation) and keep reading
- **local state stays local**: `claude-lock.json` holds org/workspace ids and is gitignored; CLI notebooks read resource ids from it. Terraform state (`*.tfstate`) is gitignored too, since it stores system prompts in plain text; `.terraform.lock.hcl` is committed
- **dotenv**: notebooks load `.env` via `find_dotenv()` so the root file is found regardless of notebook location

## Adding a recipe or an interface

1. New recipe: create `recipes/NN-topic/` with the recipe `README.md` (copy the shape of an existing one) and the `sdk/` interface first
2. New interface for an existing recipe: add the subfolder and a row to the recipe README's interface table
3. Write the notebook with alternating markdown (concept explanation) and code cells; it must create everything it needs and clean up after itself
4. Update the recipe table in the root `README.md` (the part, the row, and the SDK / CLI / Terraform columns)
5. The last markdown cell of each notebook summarizes the flow and points to related recipes
6. Mark beta or version-sensitive facts with ⚠️ (the Terraform provider is in beta)

## PDF guides

`docs/` holds a step-by-step guide as two PDFs, English and Spanish, that describe the setup, the repo layout and every recipe. They go out of date whenever the repo changes.

- After every important change (a new recipe or interface, a change to the folder structure, the setup steps or the required versions, or to what a recipe shows in the Console), ask the user whether the PDFs should be updated. Ask; don't update them unprompted and don't skip the question.
- The PDFs are built by hand with ReportLab; there is no generator script in the repo. Update both languages together and keep the existing design (cover, footer with the author's handles, section numbering).

## SDK and model defaults

- SDK: `anthropic` Python package (`client.beta.agents`, `client.beta.environments`, `client.beta.sessions`)
- SDK version: `anthropic>=2.19`, the latest release as of 2026-12-09. This is a learning cookbook, so notebooks track the latest SDK: raise this minimum when a newer release is out (`multiagent_20261001`, workflow-run events and session budgets first shipped in 1.13; the session `async_tools` parameter first shipped in 2.19)
- Default model: `claude-opus-5-5`
- Effort: set via the object form of `model`, e.g. `{"id": "claude-opus-5-5", "effort": "high"}`
- Docs: https://platform.claude.com/docs/en/managed-agents/overview
- Beta header is set automatically by the SDK for all `client.beta.*` calls
