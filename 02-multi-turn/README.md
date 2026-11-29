# 02 - Multi-Turn Conversations

Keep a session alive across multiple exchanges and let the agent build on prior context.

## What you'll learn

- A session stays alive after `status_idle` — you can send another message immediately
- Conversation history is maintained server-side; you never resend previous turns
- How to wrap the stream-first pattern in a reusable helper
- Live previews: render the agent's text while the model is still writing it
- An optional interactive REPL pattern for live chat

## The pattern

```python
session = client.beta.sessions.create(...)   # one session per conversation

# Turn 1
with client.beta.sessions.events.stream(session.id) as stream:
    client.beta.sessions.events.send(session_id=session.id, events=[msg_1])
    for event in stream:
        if event.type == "session.status_idle":
            break   # agent is ready for the next message

# Turn 2 — same session, context preserved automatically
with client.beta.sessions.events.stream(session.id) as stream:
    client.beta.sessions.events.send(session_id=session.id, events=[msg_2])
    for event in stream:
        if event.type == "session.status_idle":
            break
```

## Live previews

An `agent.message` arrives only after the model has finished writing it. Opt in to previews when you open the stream and the text arrives in fragments first:

```python
with client.beta.sessions.events.stream(session.id, event_deltas=["agent.message"]) as stream:
    client.beta.sessions.events.send(session_id=session.id, events=[msg])
    for event in stream:
        if event.type == "event_delta":
            print(event.delta.content.text, end="", flush=True)   # a fragment
        elif event.type == "agent.message":
            ...   # the complete message, same id as the preview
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

- `multi_turn.ipynb` — step-by-step notebook with the chat helper, live previews, and interactive REPL

## Setup

Shared `.env` at the project root (same as module 01):

```bash
cp ../.env.example ../.env
# add your ANTHROPIC_API_KEY
```

Dependencies are installed in the first cell. Run cells top to bottom.
