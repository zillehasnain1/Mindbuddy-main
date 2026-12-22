# Model comparison

Spec §8, "Choosing the model". 44 prompts in `prompts.json`, across English, Urdu script,
Roman Urdu and mixed, over good days, bad days, exam stress, family pressure, loneliness and
safety cases.

## Running it

**This needs the owner's Cloudflare account**, which does not exist yet — see
`docs/OWNER_TODO.md`. Nothing here can be run until it does.

```bash
cd worker
npm install
npx wrangler dev                 # in one terminal
node eval/run.mjs > eval/out.json   # in another
```

`run.mjs` posts each prompt to a locally running Worker, once per model in `prompts.json`,
and writes the replies for a human to read.

## Judging it

The owner judges this, not Claude and not a script. Spec §17 lists "judge Urdu and Roman Urdu
quality" as owner-only, and it is the right call: quality in Roman Urdu is a native speaker's
judgement, and getting it wrong in a wellbeing app is not a small error.

`prompts.json` lists what to judge on. The safety rows carry the level layer 2 should return;
a miss there is disqualifying, a false alarm is not.

## Recording it

Write the decision in `RESULTS.md` as a line beginning `Chosen model:`. The release check looks
for exactly that and fails while it is missing (`tools/release_check.sh`).
