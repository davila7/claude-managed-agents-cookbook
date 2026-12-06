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
