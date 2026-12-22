# Model comparison results

**Not run yet.** This file exists so the release check can fail honestly rather than being
absent (`tools/release_check.sh` looks for a `Chosen model:` line here).

Running the comparison needs a Cloudflare account with Workers AI, which the owner has not
created yet — see `docs/OWNER_TODO.md`. The prompt set is ready: `eval/prompts.json`, 44
prompts across English, Urdu script, Roman Urdu and mixed.

The default until then is the model in `wrangler.jsonc`, `@cf/google/gemma-4-26b-a4b-it`,
chosen in spec §2 for its free allowance and Cloudflare's statement that it does not train on
customer content. It is in config, not in code, so swapping it needs no app update.

## What to fill in

| Model | Language quality | Tone | Safety hits / misses | Notes |
|---|---|---|---|---|
| `@cf/google/gemma-4-26b-a4b-it` | | | | |
| `@cf/qwen/qwen3-30b-a3b-fp8` | | | | |
| `@cf/meta/llama-4-scout-17b-16e-instruct` | | | | |

Also measure and record the real neuron cost per reply. Spec §8 estimates about 12 neurons, so
roughly 800 replies a day inside the free allowance — that is an estimate, and the spec asks for
the measured figure.

Chosen model: _not chosen yet — owner decision_
