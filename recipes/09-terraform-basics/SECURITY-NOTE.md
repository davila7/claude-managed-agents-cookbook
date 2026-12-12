# Security note: HashiCorp incident HCSEC-2026-64 and this recipe

*December 12, 2026*

HashiCorp has reported a security incident in its CI systems and unauthorized access to HCP Terraform, which remains suspended. The official bulletin is [HCSEC-2026-64](https://discuss.hashicorp.com/t/hcsec-2026-64-security-update-regarding-hashicorp-ci-systems/78844), last updated December 11, 2026. Read it for the current state; this note only covers what it means for this recipe.

## Is this recipe affected?

No. It does not use any of the systems HashiCorp reports as affected.

- **It does not use HCP Terraform.** The recipe runs the Terraform CLI on your machine with local state. There is no `cloud` block, no remote backend and no HCP token. HashiCorp states: "Vault Self Hosted and Terraform Self Hosted customers are not impacted."
- **The Terraform CLI releases were checked.** HashiCorp reports that the Terraform releases on releases.hashicorp.com have been verified as authentic.
- **The provider is pinned.** The recipe uses one provider, `anthropics/anthropic` 0.1.0, and commits `.terraform.lock.hcl` with its checksums. `init` stops if a download does not match them.
- **No secrets live in the repository.** The API key is read from your local `.env`, and Terraform state is gitignored.

The [`opentofu/`](opentofu/) interface runs OpenTofu, which is not a HashiCorp product, and installs the provider from `registry.opentofu.org`. The bulletin does not cover it.

## What this note does not claim

- The Anthropic provider is published by Anthropic, not HashiCorp. The bulletin treats third-party providers as out of scope: they do not go through HashiCorp's CI or signing, and HashiCorp has not verified them.
- The lock files were committed on December 6 and 8, after the incident began on December 5. The provider's package checksums (`zh:` entries) in the Terraform lock file are the same ones OpenTofu recorded from its own registry. That is consistent with an unaltered release; it is not an audit.
- HashiCorp's investigation is still open.

## What to do if you run the recipe

These follow HashiCorp's guidance in the bulletin: pin dependencies with the lock file, use official distribution channels, and avoid automated upgrades.

1. Keep the committed `.terraform.lock.hcl`. Do not delete or regenerate it.
2. Run `init` with `-lockfile=readonly`, as the notebooks do, so it stops instead of updating the lock file.
3. Do not run `terraform init -upgrade`, and do not upgrade Terraform itself, until HashiCorp closes the investigation.
4. Install Terraform only from the [official channels](https://developer.hashicorp.com/terraform/install).

If you use HCP Terraform in your own projects, follow the bulletin directly. That is outside what this cookbook covers.

This note will be updated if the bulletin changes anything above, and removed once the investigation is closed.
