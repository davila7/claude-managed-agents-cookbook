terraform {
  required_version = ">= 1.11"

  required_providers {
    anthropic = {
      # The only official source address for this provider.
      source  = "anthropics/anthropic"
      version = "~> 0.1.0"
    }
  }
}

variable "organization_id" {
  description = "Your organization's UUID, from the Claude Console or `ant auth status`."
  type        = string
}

variable "system_prompt" {
  description = "The agent's system prompt. Changing it publishes a new agent version."
  type        = string
  default     = "You are a helpful assistant. Keep your answers concise."
}

# Pins this configuration to one organization. Every plan verifies that
# the credentials belong to it, and refuses to proceed otherwise.
# Credentials come from the environment (ANTHROPIC_API_KEY) or from an
# `ant auth login` profile; never write a key in this block.
provider "anthropic" {
  organization_id = var.organization_id
}

# Where the agent's tools run: an isolated cloud container with outbound
# internet access, the same environment recipe 01 creates with the SDK.
resource "anthropic_beta_environment" "sandbox" {
  name        = "terraform-basics-env"
  description = "Cloud sandbox for the Terraform basics recipe."

  config = {
    cloud = {
      networking = {
        unrestricted = {}
      }
    }
  }

  # Deletion protection is on by default, and turning it off needs its
  # own apply before a destroy. This recipe cleans up after itself, so
  # it starts with protection off. Leave it on for real agents.
  deletion_protection = false
}

# An agent bundles a model, a system prompt, and tools. Every change
# publishes a new server-side version, exported as `version`.
resource "anthropic_beta_agent" "assistant" {
  name        = "Terraform Basics Agent"
  description = "Hello-world agent defined in Terraform."

  model = {
    id = "claude-opus-5-5"
  }

  system = var.system_prompt

  # The prebuilt toolset: bash, file operations, web search and fetch.
  tools = [
    {
      agent_toolset_20260401 = {}
    },
  ]

  deletion_protection = false
}

output "environment_id" {
  value = anthropic_beta_environment.sandbox.id
}

output "agent_id" {
  value = anthropic_beta_agent.assistant.id
}

output "agent_version" {
  value = anthropic_beta_agent.assistant.version
}

# Sessions aren't Terraform resources. This output renders the body for
# the SDK's `sessions.create()`, pinned to the version just applied.
output "session_request" {
  value = jsonencode({
    agent = {
      type    = "agent"
      id      = anthropic_beta_agent.assistant.id
      version = anthropic_beta_agent.assistant.version
    }
    environment_id = anthropic_beta_environment.sandbox.id
  })
}
