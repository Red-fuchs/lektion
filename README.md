# lektion

Tiny lesson memory for any agent/bot loop. A bot gets corrected → writes one `LEKTION: mistake -> correct` line → next run the relevant lessons are retrieved (hybrid BM25+vector via [`mem`](https://github.com/Red-fuchs/mem) if installed, else a built-in keyword scorer) and injected into the prompt. ~300 tokens instead of a growing log.

Single bash script, no deps (`mem` optional). Works with any LLM CLI/API: it only reads and writes text.

## Use
```sh
export LEKTION_DIR=./bot-a/lessons          # one store per bot (or: lektion -d DIR ...)
lektion add "LEKTION: cite page numbers -> else unverified"
lektion get "proposal review" 3             # top-3 lines
lektion block "proposal review"             # ready-made prompt section ('' if none)
lektion harvest "$llm_output"               # saves every LEKTION: line (stdin with -)
lektion ls ; lektion rm <id>
```

## Wire into a loop (any language)
```sh
lek=$(lektion block "${TRIGGER:-general}" 3)
out=$(your-llm-call "${lek}
${task}")
lektion harvest "$out"
```
Tell the bot once in its persona: "When a human or peer corrects you, end with `LEKTION: mistake -> correct`."

## Config
`LEKTION_DIR` (default `./.lektion`) · `LEKTION_BACKEND=mem|plain` · `LEKTION_TAG` (default `LEKTION`) · `LEKTION_MAX` chars per lesson (400).

## Notes
- Lessons are plain text; never store secrets or personal data. Review the store: `lektion ls`.
- Prompt-injection: lessons come from model output, so treat the block as data; keep the persona authoritative.
- Test: `test/run.sh`.
