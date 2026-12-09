# Interfaces

The cookbook reaches the same results through three interfaces. They don't cover the same ground.

## What each one covers

| | Python SDK | `ant` CLI | Terraform ⚠️ beta |
|---|---|---|---|
| Define environments and agents | `client.beta.environments.create()`, `client.beta.agents.create()` | `environment.yaml` + `agent.md`, reconciled with `ant apply` | `anthropic_beta_environment`, `anthropic_beta_agent`, applied with `terraform apply` |
| Run sessions, send events, stream | Yes | Yes | No. Sessions aren't resources |
| Where the ids live | In your code or your own storage | `claude-lock.json` (gitignored) | Terraform state (gitignored) and `terraform output` |
| Change review | Code review of the Python | Plan shown by `ant apply` | `terraform plan` |
| Folder in a recipe | `sdk/` | `cli/` | `terraform/` |

A Terraform recipe therefore has two halves: HCL defines the resources, and a notebook reads `terraform output` and runs the session with the SDK.

### Terraform or OpenTofu

[OpenTofu](https://opentofu.org/) runs the same `main.tf` with the same provider plugin. ⚠️ Anthropic's provider docs name Terraform only; the rows below were verified with OpenTofu 1.13.11 and provider 0.1.0 in [recipe 09](../recipes/09-terraform-basics/opentofu/).

| | Terraform | OpenTofu |
|---|---|---|
| Binary | `terraform` | `tofu` |
| Provider registry | `registry.terraform.io` | `registry.opentofu.org` |
| Provider signature on `init` | Verified | Skipped: the registry holds no signing keys for this provider. Checksums in the lock file are still enforced |
| `.terraform.lock.hcl` entry | `registry.terraform.io/anthropics/anthropic` | `registry.opentofu.org/anthropics/anthropic`. One lock file can't serve both tools |
| `main.tf`, state file name, `TF_VAR_*`, commands and flags | — | The same |
| Folder in a recipe | `terraform/` | `opentofu/` |

## The same agent in three formats

An agent with the built-in toolset and web search turned off.

**Python SDK**

```python
agent = client.beta.agents.create(
    name="assistant",
    model="claude-opus-5-5",
    system="You are a concise, careful assistant.",
    tools=[
        {
            "type": "agent_toolset_20260401",
            "configs": [{"name": "web_search", "enabled": False}],
        }
    ],
)
```

**`ant` CLI: `agent.md`**

```markdown
---
name: assistant
model: claude-opus-5-5
tools:
  - type: agent_toolset_20260401
    configs:
      - name: web_search
        enabled: false
---

You are a concise, careful assistant.
```

**Terraform: `main.tf`** ⚠️ beta; arguments can change. Check the [provider docs](https://platform.claude.com/docs/en/cli-sdks-libraries/sdks/terraform).

```hcl
resource "anthropic_beta_agent" "assistant" {
  name = "assistant"

  model = {
    id = "claude-opus-5-5"
  }

  system = "You are a concise, careful assistant."

  tools = [
    {
      agent_toolset_20260401 = {
        configs = [
          { web_search = { enabled = false } },
        ]
      }
    },
  ]
}
```

Note the shape change in HCL: where the API uses a `type` or `name` field, Terraform uses it as the key of a nested object.

---

[← Reference](README.md) · [Home](../README.md)
