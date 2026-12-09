# Claude Managed Agents Cookbook

Runnable recipes for [Claude Managed Agents](https://platform.claude.com/docs/en/managed-agents/overview): from a minimal hello-world up to dynamic workflows, where the agent writes a program that runs many agents in parallel, and on to deploying agents as code.

<p>
  <a href="00-start-here/">Start here</a> ·
  <a href="#recipes">Recipes</a> ·
  <a href="reference/">Reference</a> ·
  <a href="sample-data/">Sample data</a>
</p>

Each recipe answers one "how do I…" question and runs on its own. Pick the one you need; you don't have to read them in order.

> The notebooks call the real API, so running them costs money. Recipes 01–05 cost cents each; 06 and 07 run several agents, and each session sets a budget ($3 and $5) as a hard cap.

## Status

_Updated 2026-12-09._

| Part | Recipes | Status |
|---|---|---|
| **I–IV · Run agents** | 01–07, each with `sdk/` and `cli/` | ✅ 14 notebooks available |
| **V · Deploy** | 09 Terraform basics | ✅ Available with Terraform and with OpenTofu. Both run end to end against the Claude API with provider `anthropics/anthropic` 0.1.0 |
| | 08, 10, 11, 12 | 🔜 Planned |
| | 13 Cloud platforms, 14 Ship the app | 🔜 Planned; see [Platforms](#platforms) for what each platform supports |

Recipe 03 (SDK) now has a section on async tools ⚠️ beta, which needs `anthropic>=2.19`. Next up: recipe 10 (versions and rollouts).

## Recipes

A recipe is a folder with one subfolder per **interface**: the same result, reached with a different tool. An interface appears only where it has something to teach.

| | # | Recipe | You want to | SDK | CLI | Terraform |
|---|---|---|---|---|---|---|
| **I · Core flow** | 01 | [Basics](recipes/01-basics/) | Run one agent end to end: environment → agent → session → stream | [✅](recipes/01-basics/sdk/) | [✅](recipes/01-basics/cli/) | — |
| | 02 | [Multi-turn](recipes/02-multi-turn/) | Keep a session alive across messages, with live text previews | [✅](recipes/02-multi-turn/sdk/) | [✅](recipes/02-multi-turn/cli/) | — |
| **II · Capabilities** | 03 | [Tools and permissions](recipes/03-tools-and-permissions/) | Run custom tools, approve tool calls, restrict web and network access, keep working while a slow tool runs | [✅](recipes/03-tools-and-permissions/sdk/) | [✅](recipes/03-tools-and-permissions/cli/) | — |
| | 04 | [Files](recipes/04-files/) | Mount files into the sandbox and download the agent's outputs | [✅](recipes/04-files/sdk/) | [✅](recipes/04-files/cli/) | — |
| **III · Control** | 05 | [Session control](recipes/05-session-control/) | Cap spend, steer, interrupt, reconnect and resume a session | [✅](recipes/05-session-control/sdk/) | [✅](recipes/05-session-control/cli/) | — |
| **IV · Orchestration** | 06 | [Subagents](recipes/06-subagents/) | Have a lead agent delegate to specialist subagents, or consult an advisor model mid-turn | [✅](recipes/06-subagents/sdk/) | [✅](recipes/06-subagents/cli/) | — |
| | 07 | [Dynamic workflows](recipes/07-dynamic-workflows/) | Let the agent write a workflow that runs many agents in phases | [✅](recipes/07-dynamic-workflows/sdk/) | [✅](recipes/07-dynamic-workflows/cli/) | — |
| **V · Deploy** | 08 | Agents as code *(planned)* | Define the same agent three ways and keep its ids: SDK calls, `ant apply`, Terraform | | 🔜 | 🔜 |
| | 09 | [Terraform basics](recipes/09-terraform-basics/) | `terraform apply` an environment and agent, then run a session with the SDK | | | [✅](recipes/09-terraform-basics/terraform/) · [OpenTofu ✅](recipes/09-terraform-basics/opentofu/) |
| | 10 | Versions and rollouts *(planned)* | Pin sessions to an agent version, import existing agents, handle drift and deletion protection | | | 🔜 |
| | 11 | Scheduled deployments *(planned)* | Start sessions on a schedule | | | 🔜 |
| | 12 | CI pipeline *(planned)* | Plan on pull request, apply on merge | | | 🔜 |
| | 13 | Cloud platforms *(planned)* | Deploy the same agent on another platform by changing the Terraform provider: Claude Platform on AWS, Google Cloud, Amazon Bedrock | | | 🔜 |
| | 14 | Ship the app *(planned)* | Host the app that creates sessions and reads the stream: Vercel, Cloudflare, Azure | 🔜 | | |

✅ available · 🚧 in progress · 🔜 planned · — not applicable (the recipe is about running sessions, which the interface doesn't cover)

### Platforms

Recipes 13 and 14 get one subfolder per platform, added as each platform supports it. A platform plays one of two roles: it hosts the **agent** (where the agent and environment are defined), or it hosts your **app** (the code that creates sessions and reads the stream).

| Platform | Role | Status | Goes in |
|---|---|---|---|
| Claude API | Agent | ✅ what recipes 01–07 use | every recipe |
| Claude Platform on AWS | Agent | 🔜 supported by the Terraform provider ⚠️ beta | `13-cloud-platforms/terraform/aws/` |
| Google Cloud | Agent | 🔜 supported by the Terraform provider ⚠️ beta | `13-cloud-platforms/terraform/google-cloud/` |
| Amazon Bedrock | Agent | 🔜 supported by the Terraform provider with its own resource types ⚠️ beta | `13-cloud-platforms/terraform/bedrock/` |
| Azure | Agent | Not in the Terraform provider docs yet. Add it to recipe 13 when it is supported | `13-cloud-platforms/terraform/azure/` |
| Vercel | App | 🔜 to verify: event streaming within function time limits | `14-ship-the-app/vercel/` |
| Cloudflare | App | 🔜 to verify: event streaming within function time limits | `14-ship-the-app/cloudflare/` |
| Azure | App | 🔜 to verify | `14-ship-the-app/azure/` |

When a platform gains support, add its row here and its subfolder to the recipe. Don't add a platform the official docs don't back.

### The three interfaces

| Interface | Defines agents and environments | Runs sessions | Folder |
|---|---|---|---|
| **Python SDK** | Yes, with `client.beta.agents.create()` | Yes | `sdk/` |
| **`ant` CLI** | Yes, with files reconciled by `ant apply` | Yes | `cli/` |
| **Terraform** ⚠️ beta | Yes, with HCL and `terraform apply` | No. Sessions aren't Terraform resources; run them with the SDK or `ant` | `terraform/` |

That is why Terraform lives in Part V and not in every recipe: it changes how you *define and ship* an agent, not how you talk to it.

**OpenTofu** runs the same HCL with the same provider, so it is a variant of the Terraform interface and not a fourth one. Recipe 09 has an [`opentofu/`](recipes/09-terraform-basics/opentofu/) folder that runs the flow with `tofu` and shows what differs. ⚠️ Anthropic's provider docs name Terraform only. Details and a side-by-side of the three formats are in [reference/interfaces.md](reference/interfaces.md).

### If you're new, a good order

```
01 basics → 02 multi-turn → 03 tools & permissions → 04 files → 05 session control → 06 subagents → 07 dynamic workflows → V deploy
```

## Quick start

```bash
cp .env.example .env               # then set ANTHROPIC_API_KEY=sk-ant-...
python3 -m venv .venv && source .venv/bin/activate
pip install -U "anthropic>=2.19" python-dotenv jupyter
jupyter lab recipes/01-basics/sdk/hello_world.ipynb
```

The full setup, including the `ant` CLI for the `cli/` notebooks and Terraform or OpenTofu for the `terraform/` and `opentofu/` ones, is in [Start here](00-start-here/). If a call fails, see [Troubleshooting](reference/troubleshooting.md).

**Step-by-step guide (PDF):** [English](docs/Claude-Managed-Agents-Guide-EN.pdf) · [Español](docs/Claude-Managed-Agents-Guia-ES.pdf). It covers what Managed Agents is, VS Code setup, and what to watch on platform.claude.com while you run each recipe.

## Repo structure

```
.
├── 00-start-here/       ← setup, core concepts, conventions
├── recipes/             ← NN-<topic>/README.md + one folder per interface
│   └── 03-tools-and-permissions/
│       ├── README.md    ← what the recipe solves, which interface to pick
│       ├── sdk/         ← Python SDK notebook
│       └── cli/         ← ant CLI notebook + agent.md + environment.yaml
│   └── 09-terraform-basics/
│       ├── terraform/   ← main.tf + notebook that applies it and runs a session
│       └── opentofu/    ← the same HCL, run with OpenTofu
├── reference/           ← lookup: interfaces side by side, troubleshooting
├── sample-data/         ← fictitious data shared by recipes
├── docs/                ← PDF guides
└── CLAUDE.md            ← repo rules for Claude Code
```

## License

[MIT](LICENSE)
