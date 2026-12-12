# 09 - Terraform Basics (Terraform)

The agent from [`01-basics/`](../../01-basics/), defined in Terraform. `main.tf` declares the environment and the agent; the notebook applies it and runs a session with the Python SDK.

> ⚠️ The Terraform provider is in beta (`anthropics/anthropic` 0.1.x). Resource types and arguments can change. See the [provider docs](https://platform.claude.com/docs/en/cli-sdks-libraries/sdks/terraform).

## What you'll build

```
main.tf              →  environment + agent as code
terraform init       →  install the provider, pin its release
terraform plan       →  see what would change; changes nothing
terraform apply      →  create or update; ids recorded in state
terraform output     →  ids and version handed to your code
sessions.create()    →  the SDK runs the session
terraform destroy    →  delete the environment, archive the agent
```

## What Terraform covers

| Object | Handled by | How |
|--------|-----------|-----|
| **Environment** | Terraform | `anthropic_beta_environment` |
| **Agent** | Terraform | `anthropic_beta_agent` |
| **Session** | Python SDK | `client.beta.sessions.create()`, fed by `terraform output` |

Sessions aren't Terraform resources: a session is a run, not a definition.

## The HCL shape

Where the API uses a `type` field, HCL uses it as the key of a nested object:

| API / SDK | Terraform |
|---|---|
| `"networking": {"type": "unrestricted"}` | `networking = { unrestricted = {} }` |
| `tools=[{"type": "agent_toolset_20260401"}]` | `tools = [{ agent_toolset_20260401 = {} }]` |
| `model="claude-opus-5-5"` | `model = { id = "claude-opus-5-5" }` |

## From outputs to a session

`main.tf` renders the body for `sessions.create()` as an output, pinned to the agent version just applied:

```python
outputs = json.loads(subprocess.run(["terraform", "output", "-json"], ...).stdout)
session = client.beta.sessions.create(**json.loads(outputs["session_request"]["value"]))
```

## Things to know

- **Deletion protection is on by default.** A protected resource can't be destroyed until an earlier apply sets `deletion_protection = false`. This recipe creates both resources with protection off so that it can clean up in one step. Leave it on for real agents.
- **Every change to the agent publishes a new version.** `anthropic_beta_agent.assistant.version` starts at 1. A session that names a version stays on it.
- **State is sensitive.** `terraform.tfstate` stores the system prompt in plain text and the ids of your organization. It is gitignored. For real use, keep state in an encrypted remote backend.
- **The lock file is committed.** `.terraform.lock.hcl` pins the provider release. The notebook runs `terraform init -lockfile=readonly`, which stops if the download doesn't match the lock file instead of updating it. The release changes only when you run `terraform init -upgrade`.
- ⚠️ **HashiCorp security incident, December 2026.** This recipe does not use HCP Terraform. What that means for it, and what to avoid for now, is in the [security note](../SECURITY-NOTE.md).

## Files

- `terraform_basics.ipynb` — step-by-step notebook: init, plan, apply, session, new version, destroy
- `main.tf` — the provider, the environment, the agent and the outputs
- `.terraform.lock.hcl` — the pinned provider release (committed)
- `terraform.tfstate`, `.terraform/` — written by Terraform; gitignored

## Setup

**1. Install Terraform**, version 1.11 or later: see [Install Terraform](https://developer.hashicorp.com/terraform/install).

**2. Add your organization ID to the root `.env`**, next to the API key:

```bash
ANTHROPIC_API_KEY=sk-ant-...
TF_VAR_organization_id=00000000-0000-0000-0000-000000000000
```

Find the ID on the [Organization settings](https://platform.claude.com/settings/organization) page of the Claude Console, or in the output of `ant auth status`. The provider checks before every plan that the key belongs to that organization.

**3. Use a workspace-scoped API key.** That is the kind the other recipes use. Admin API keys and keys scoped to the whole organization can't manage agents through the provider.

## Useful commands

```bash
terraform plan                          # what would change; changes nothing
terraform output -raw session_request   # the body for sessions.create()
terraform state list                    # the resources Terraform manages
terraform plan -refresh-only            # show changes made outside Terraform
TF_LOG_PROVIDER=DEBUG terraform apply 2> provider.log   # log every API call
```
