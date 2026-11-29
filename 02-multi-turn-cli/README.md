# 02 - Multi-Turn Conversations (CLI)

The same multi-turn flow as [`02-multi-turn/`](../02-multi-turn/), driven from the terminal with Anthropic's **`ant`** CLI instead of the Python SDK. One section, two flavors: the SDK for application code, the CLI for ad-hoc control-plane work and version-controlled YAML.

## What you'll learn

- Create **one session** and reuse it across turns — the crux of multi-turn
- Conversation history is kept **server-side**; you never resend previous turns
- Wrap the per-turn stream-first choreography in a reusable `chat()` helper
- Live previews: render the agent's text while the model is still writing it

## The pattern

Agents and environments are static — declare them in `environment.yaml` / `agent.md` and reconcile with `ant apply` (re-runs are a no-op thanks to `claude-lock.json`). The session is created **once** and reused; each turn repeats the stream-first dance. Streaming needs to read events live, so we drive `ant` from Python with `subprocess`:

```python
# One session, created once and kept in session_id
_session = !ant beta:sessions create --agent '{agent_ref}' --environment-id {env_id} --transform id -r
session_id = _session[0]

def chat(message):
    # Open the event stream FIRST (stream-before-send), then send, then read until idle.
    stream = subprocess.Popen(["ant", "beta:sessions:events", "stream",
        "--session-id", session_id, "--format", "json"], stdout=subprocess.PIPE, text=True, bufsize=1)
    subprocess.run(["ant", "beta:sessions:events", "send", "--session-id", session_id],
        input=json.dumps({"events": [{"type": "user.message",
            "content": [{"type": "text", "text": message}]}]}), text=True, check=True)
    # ...json.loads each event; print agent.message text until session.status_idle...

chat("What's the largest planet in our solar system?")
chat("How many moons does it have?")     # context preserved automatically
```

> **Why Python, not `%%bash`?** ant's `{name}<` process-substitution needs bash ≥ 4.1, but macOS ships bash 3.2; and `--format jsonl` buffers until the stream ends when piped. Reading `--format json` from Python `subprocess` is portable, delivers each event as it arrives, and `json.loads` parses it into the same shape the SDK yields.

## Live previews

An `agent.message` arrives only after the model has finished writing it. Add `--event-delta agent.message` to the stream command and the text arrives in fragments first:

```bash
ant beta:sessions:events stream --session-id "$SESSION_ID" --format json --event-delta agent.message
```

| Event | Meaning |
|---|---|
| `event_start` | A message is about to be written; carries the id it will have |
| `event_delta` | The next fragment of that message's text |
| `agent.message` | The complete message: always the record of truth |

Previews are best effort and never stored, so the notebook's `chat_live()` prints fragments as they come and then reconciles with the complete message.

## Session status reference

| Status | Meaning |
|---|---|
| `session.status_idle` | Agent finished its turn — send another message |
| `session.status_terminated` | Session closed — create a new one |

## Files

- `multi_turn_cli.ipynb` — step-by-step notebook running `ant` commands cell by cell
- `environment.yaml` / `agent.md` — written by the notebook; the version-controlled resource definitions
- `claude-lock.json` — written by `ant apply`; gitignored in this repo

## Setup

Requires the `ant` CLI (>= 1.40) installed and authenticated — see [`01-basics-cli/`](../01-basics-cli/#setup) for install and auth details. The setup cell loads `ANTHROPIC_API_KEY` from the shared root `.env` and clears Jupyter's `FORCE_COLOR` (which would otherwise make `ant` emit ANSI color codes into its JSON/YAML and break parsing):

```bash
cp ../.env.example ../.env
# edit ../.env and add your ANTHROPIC_API_KEY
```

Run cells top to bottom.
