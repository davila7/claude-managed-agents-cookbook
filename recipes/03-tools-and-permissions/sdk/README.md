# 03 - Tools and Permissions

Your client takes part in the agent's turn: run custom tools in your own system, and approve or deny built-in tool calls before they execute.

## What you'll learn

- Tune the built-in toolset with `configs`: disable tools, set a `permission_policy` per tool
- Define a **custom tool** — the agent calls it, your code runs it
- Answer pauses: `user.custom_tool_result` for custom tools, `user.tool_confirmation` for `always_ask`
- Read `stop_reason` on `session.status_idle` to know whether the turn is really over
- Let the server judge each call with the `auto` policy, and switch to it by updating the agent (new version)
- Restrict the web tools to specific sites with `allowed_domains` / `blocked_domains`
- Restrict the sandbox's network with a `limited` environment and `allowed_hosts`, and see how the two layers must agree
- Keep the agent working while a slow custom tool runs, with `async_tools` on the session ⚠️ beta

## Two kinds of pause

| Pause | The agent emits | You answer with |
|---|---|---|
| Custom tool | `agent.custom_tool_use` | `user.custom_tool_result` (`custom_tool_use_id`) |
| Built-in tool under `always_ask` | `agent.tool_use` with `evaluated_permission: "ask"` | `user.tool_confirmation` (`tool_use_id`, `allow` / `deny`) |

## The pattern: answer on arrival

```python
for event in stream:
    match event.type:
        case "agent.custom_tool_use":
            result, is_error = run_my_tool(event.name, event.input)
            send({"type": "user.custom_tool_result", "custom_tool_use_id": event.id,
                  "content": [{"type": "text", "text": result}], "is_error": is_error})
        case "agent.tool_use" if event.evaluated_permission == "ask":
            send({"type": "user.tool_confirmation", "tool_use_id": event.id, "result": "allow"})
        case "session.status_idle":
            if event.stop_reason.type == "requires_action":
                continue        # already answering — keep reading
            break               # end_turn, budget_reached, ...
```

Answering each call as its event arrives (instead of waiting for the `requires_action` idle) keeps working once a session runs several agents, where that idle may never come.

## Permission policies

| Policy | Behavior |
|---|---|
| `always_allow` | Runs with no confirmation (default for the built-in toolset) |
| `always_ask` | Pauses until your client sends `allow` or `deny` |
| `auto` | The server runs it, denies it, or pauses for you |

Custom tools aren't governed by permission policies — your code decides whether to run them.

## Web and network restrictions

Two layers, set in two places:

| Layer | Where | Governs | Matching |
|---|---|---|---|
| `allowed_domains` / `blocked_domains` | The web tool's `configs` entry on the agent | That tool only | A domain covers itself and its subdomains |
| `networking: limited` + `allowed_hosts` | The environment | The sandbox (`bash`) **and** the web tools | Exact host; `*.example.com` for subdomains |

```python
{"name": "web_fetch", "enabled": True, "allowed_domains": ["wikipedia.org"], "max_content_tokens": 5000}
```

```python
"networking": {"type": "limited", "allowed_hosts": ["wikipedia.org", "*.wikipedia.org"]}
```

- A fetch outside the tool's list comes back to the agent as an error result (`url_not_allowed`); your client sees no exception.
- A web tool's `allowed_domains` must fit inside a `limited` environment's `allowed_hosts`, or creating the session fails with a 400.
- A host listed in `allowed_hosts` is open to the sandbox too. There is one list per environment.

## Async tools ⚠️ beta

In a regular session a custom tool call that waits on you blocks the turn: the agent does nothing else, and a new `user.message` is rejected with a 400 until you send the result. Turn async tools on when you create the session and the agent keeps working and answering while the call is open:

```python
client.beta.sessions.create(
    agent={"type": "agent", "id": agent.id, "version": agent.version},
    environment_id=environment.id,
    async_tools={"type": "enabled"},   # can't be changed afterward
    budget={"type": "limit", "max_list_cost": {"amount": "100", "currency": "USD"}},
)
```

- Nothing changes on the tool or the agent, and there are no new events. Run the slow tool in a thread and send one `user.custom_tool_result` when it's done.
- The notebook runs the same turn twice, with a 20-second tool. Regular session: the second question is rejected. Async session: it is answered in about 5 seconds, and the slow result is reported when it arrives.
- Needs `anthropic>=2.19` and a model that supports async tools. Verified with `claude-opus-5-5` on 2026-12-09.
- A pending approval holds one call, not the agent. Read [Use async tools safely](https://platform.claude.com/docs/en/managed-agents/async-tools-safety) before relying on `always_ask` for a risky step.
- Docs: [Async tools in Claude Managed Agents](https://platform.claude.com/docs/en/managed-agents/async-tools). The Messages API has [its own async tools](https://platform.claude.com/docs/en/agents-and-tools/tool-use/async-tools) (`status: "running"` results and a wait tool); that mechanism doesn't apply here.

## Files

- `tools_and_permissions.ipynb` — inventory agent with a custom `lookup_stock` tool and `bash` under `always_ask`, then `auto`; then `web_fetch` limited to one site, a `limited` network environment, and a slow tool run with and without async tools

## Setup

Shared `.env` at the project root (same as module 01). Dependencies are installed in the first cell. Run cells top to bottom.

CLI version: [`03-tools-and-permissions/cli/`](../cli/).
