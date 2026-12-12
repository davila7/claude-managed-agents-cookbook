# 09 - Terraform Basics (OpenTofu)

The recipe from [`../terraform/`](../terraform/), run with [OpenTofu](https://opentofu.org/), the open-source fork of Terraform. Same HCL, same provider plugin, the `tofu` binary instead of `terraform`. The notebook applies the configuration and runs a session with the Python SDK.

> ⚠️ The provider is in beta (`anthropics/anthropic` 0.1.x), and Anthropic's [provider docs](https://platform.claude.com/docs/en/cli-sdks-libraries/sdks/terraform) name Terraform only. This folder was verified by running it end to end with OpenTofu 1.13.11 on 2026-12-09.

## What you'll build

```
main.tf            →  environment + agent as code
tofu init          →  install the provider from registry.opentofu.org
tofu plan          →  see what would change; changes nothing
tofu apply         →  create or update; ids recorded in state
tofu output        →  ids and version handed to your code
sessions.create()  →  the SDK runs the session
tofu destroy       →  delete the environment, archive the agent
```

## What changes with OpenTofu

| | Terraform | OpenTofu |
|---|---|---|
| Binary | `terraform` | `tofu` |
| `main.tf` | — | The same HCL. Only the names and descriptions of the two resources differ, to tell them apart in the Console |
| Registry the provider comes from | `registry.terraform.io` | `registry.opentofu.org` |
| Provider files | — | The same: all 19 checksums in Terraform's lock file are also in OpenTofu's |
| Provider signature on `init` | Verified | ⚠️ Skipped |
| Entry in `.terraform.lock.hcl` | `registry.terraform.io/anthropics/anthropic` | `registry.opentofu.org/anthropics/anthropic` |
| State file, `TF_VAR_*` variables, command names and flags | — | The same |
| Named in Anthropic's provider docs | Yes | No |

## Things to know

- **The signature check is skipped.** `tofu init` prints: `Signature validation was skipped due to the registry not containing GPG keys for this provider`. OpenTofu still checks the download against the checksums in `.terraform.lock.hcl`, so the committed lock file is the only verification. Don't delete it. The notebook runs `tofu init -lockfile=readonly`, which stops on a mismatch instead of updating the file.
- **One lock file serves one tool.** The lock entry names the registry. Run `tofu init` in a folder that holds Terraform's lock file and OpenTofu replaces the `registry.terraform.io` entry with its own. That is why this interface has its own folder. In your own project, pick one tool per configuration.
- **`required_version` applies to OpenTofu's own version.** `main.tf` asks for `>= 1.11`, and OpenTofu compares that with its version number, not with Terraform's.
- **Everything in [`../terraform/README.md`](../terraform/README.md) still applies:** deletion protection, a new agent version on every change, state that holds the system prompt in plain text.

## Files

- `opentofu_basics.ipynb` — step-by-step notebook: init, plan, apply, session, new version, destroy
- `main.tf` — the provider, the environment (`opentofu-basics-env`), the agent (`OpenTofu Basics Agent`) and the outputs
- `.terraform.lock.hcl` — the pinned provider release for the OpenTofu registry (committed)
- `terraform.tfstate`, `.terraform/` — written by OpenTofu; gitignored

## Setup

**1. Install OpenTofu**, version 1.11 or later: see [Installing OpenTofu](https://opentofu.org/docs/intro/install/).

**2. Add your organization ID to the root `.env`**, next to the API key:

```bash
ANTHROPIC_API_KEY=sk-ant-...
TF_VAR_organization_id=00000000-0000-0000-0000-000000000000
```

Find the ID on the [Organization settings](https://platform.claude.com/settings/organization) page of the Claude Console, or in the output of `ant auth status`.

**3. Use a workspace-scoped API key.** That is the kind the other recipes use. Admin API keys and keys scoped to the whole organization can't manage agents through the provider.

## Useful commands

```bash
tofu plan                          # what would change; changes nothing
tofu output -raw session_request   # the body for sessions.create()
tofu state list                    # the resources OpenTofu manages
tofu providers lock -platform=linux_amd64 -platform=darwin_arm64   # add checksums for more platforms
```
