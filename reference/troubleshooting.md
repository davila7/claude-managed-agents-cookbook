# Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Every SDK call fails with `APIConnectionError: Connection error.` | An old `brotli` package. The SDK's HTTP client needs Brotli 1.2 or later to decode compressed responses, and the real `TypeError` is hidden behind the connection error | `pip install -U "brotli>=1.2"`, then restart the kernel |
| A `cli/` notebook can't find `ant` right after you installed it | The Jupyter kernel started before the install, so the binary isn't on its `PATH` | Restart the kernel |
| `ant` output in a notebook has stray characters and won't parse as JSON or YAML | Jupyter sets `FORCE_COLOR`, which adds color codes to `ant`'s output | Run the notebook's setup cell: it clears `FORCE_COLOR` and sets `TERM=dumb` |
| `ant` doesn't recognize `apply` | `ant` is older than 1.40 | Upgrade `ant` to 1.40 or later |

---

[← Reference](README.md) · [Home](../README.md)
