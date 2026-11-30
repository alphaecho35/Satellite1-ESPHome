# Draft — reply on FutureProofHomes/Satellite1-ESPHome issue #532
# Post as alphaecho35 (gh api comment). Greg GO required before posting.

## Reply text (draft)

@crashoveride720's builder workaround is right about the mechanism — ESPHome's `type: local` model entries do work, and we've now been running a custom wake word on a Satellite1 for a full day. Sharing what a field-tested deployment surfaced, in case it helps shape a first-class feature (and happy to contribute):

**What we did:** trained a custom openWakeWord model (hey_pal: `.json` manifest + `.tflite`, cutoff 0.36), forked this repo at the installed tag, added it to the `micro_wake_word.models` list in `config/common/voice_assistant.yaml`, built locally with ESPHome 2026.10.2, and OTA-flashed over the LAN. Wake words now dual-slot ("Hey Pal" slot 1, stock fallback slot 2) — the two select entities both work as active models.

**Four packaging gaps a user hits today (the ones worth solving so this works "w/o writing custom firmware"):**

1. **Post-reboot enablement gap.** After a reboot/OTA the engine starts (`mww_running=1`) but HA's wake-word select configuration is only pushed when the user changes it, so custom models can sit disabled and the unit silently answers nothing. We patched the `start_micro_wake_word` script to explicitly `micro_wake_word.enable_model` the configured words after its gate. A stock config that re-applies selected models at boot would fix this for everyone.
2. **No supported model supply path.** We host our model blobs in our fork and pull them via URL in the YAML; the dashboard builder has no upload step for model files. If web UI v2 is planning wake-word management, model upload + validation (cutoff display) is the piece that would make #532 closeable.
3. **Version pairing with XMOS.** The ESP↔XMOS auto-flash is version-paired; reflashing ESP firmware lagging an XMOS update can strand the audio co-processor half-flashed — wake detection dies while every other entity stays healthy. Whatever wake-word flow ships, pairing it to the release train (or exposing the XMOS pairing state in the UI) matters.
4. **Rebase friction.** Custom models pinned by URL/tag make per-release rebases manual. A `substitution`-style user models block in the stock packages (e.g. a `custom_wake_word.yaml` override the dashboard merges) would keep forks to a one-file diff.

If useful, I can (a) contribute a docs PR documenting the custom-model flow end-to-end (build, OTA, model enablement, rollback), and/or (b) donate the hey_pal model pair (same CC-BY lineage as the openWakeWord base models) as a bundled example, and/or (c) prototype the config packaging as a PR against web_ui_v2 once it's ready for third-party input. Tell me which shape you'd want and it's on my bench.

## Notes for Greg
- Posting = one `gh api` comment on #532 from your account; nothing else touched.
- Option (b): model files exist locally (workspace/hey-pal-models/Hey_Pal_seed2_robust_20261130_040916/); licensing = derivative of openWakeWord CC-BY 4.0 pretrained base — attribution required if bundled.
- Option (c) is the heaviest lift; suggest offering (a)+(b) first.
- Watch job 1b5cd2d8b621 (Mondays 09:00, change-gated) will report the moment upstream ships official support; at that point we rebase pal-fork onto the stock flow and rejoin the update stream.
