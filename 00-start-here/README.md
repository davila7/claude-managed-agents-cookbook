# Start here

Everything you need once, before any recipe: setup, the three objects every recipe uses, and the conventions the notebooks share.

## How the cookbook is organized

| Section | Answers | Use it when |
|---|---|---|
| [Recipes](../README.md#recipes) | "How do I do X with Managed Agents?" | You want working code for one task |
| [Reference](../reference/) | "What was the command, the format, the fix?" | You need a specific fact |
| [Sample data](../sample-data/) | — | A recipe needs input files |

A recipe is self-contained: it creates what it needs and runs without the others. Inside a recipe, each **interface** (`sdk/`, `cli/`, `terraform/`) reaches the same result with a different tool.

## Setup

**1. Clone and configure your API key**

```bash
cp .env.example .env
# edit .env and set ANTHROPIC_API_KEY=sk-ant-...
```

One `.env` at the project root is shared by every notebook. Notebooks find it with `find_dotenv()`, wherever they live.

**2. Create a virtual environment and install dependencies**

```bash
python3 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -U "anthropic>=2.18" python-dotenv jupyter
```

In VS Code, pick `.venv` as the notebook kernel (**Select Kernel → Python Environments → .venv**).

> Each notebook also runs `%pip install -U anthropic python-dotenv` in its first cell, so the SDK stays up to date when you execute it.

**3. For the `cli/` notebooks: install `ant`**

You need Anthropic's `ant` CLI, **version 1.40 or later** (for `ant apply`):

```bash
brew install anthropics/tap/ant                                  # macOS
go install github.com/anthropics/anthropic-cli/cmd/ant@latest    # anywhere with Go
```

If you install it while a Jupyter kernel is running, restart the kernel so the new binary is on `PATH`.

**4. For the `terraform/` notebooks: install Terraform**

You need [Terraform](https://developer.hashicorp.com/terraform/install) **1.11 or later**, and your organization's UUID in the root `.env`:

```bash
TF_VAR_organization_id=00000000-0000-0000-0000-000000000000
```

Find it on the [Organization settings](https://platform.claude.com/settings/organization) page of the Claude Console, or in the output of `ant auth status`.

The `opentofu/` notebooks need [OpenTofu](https://opentofu.org/docs/intro/install/) **1.11 or later** instead, and the same variable.

**5. Open a notebook**

```bash
jupyter lab
# or open the .ipynb file directly in VS Code
```

### Prerequisites

- Python 3.10+ (the notebooks use `match` statements)
- Jupyter (JupyterLab, VS Code, or similar)
- A [Claude API key](https://platform.claude.com/settings/keys) (Managed Agents is enabled by default for API accounts)

## Core concepts

| Object | Lifecycle | Purpose |
|--------|-----------|---------|
| **Environment** | Create once | Sandboxed container where tools run (bash, files, code execution) |
| **Agent** | Create once | Persisted, versioned config: model, system prompt, tools |
| **Session** | Per run | Links agent + environment; Anthropic runs the agent loop |

**In production:** persist `environment.id` and `agent.id`. Don't recreate them on every run. Part V of the [recipe index](../README.md#recipes) is about exactly this.

## Conventions every recipe follows

- **Stream-first.** Open the event stream before sending a message, or you miss early events:

  ```python
  with client.beta.sessions.events.stream(session.id) as stream:
      client.beta.sessions.events.send(session_id=session.id, events=[...])
      for event in stream:
          ...
  ```

- **Create once, reuse ids.** Creating the environment and agent is a setup step, not a per-run step.
- **Version pinning.** Sessions reference `agent.id` and `agent.version` explicitly.
- **Termination check.** Event loops stop on `session.status_terminated`, and on `session.status_idle` only when its `stop_reason` says the turn is over (`end_turn`). `requires_action` means your client must answer and keep reading.
- **Local state stays local.** `claude-lock.json` (from `ant apply`) and Terraform state hold your organization's ids, so they are gitignored.
- **⚠️** marks anything in beta or version-sensitive. Verify it in the [official docs](https://platform.claude.com/docs/en/managed-agents/overview) before relying on it.

---

[← Home](../README.md) · [01 · Basics →](../recipes/01-basics/)
