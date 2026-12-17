# audio/data/voice

The instructor's callouts: one WAV for each phrasing of the
text table's `callout` (`ui/i18n/en.toml`), named by its scene and its place
among the scene's phrasings (`start.0.wav`, `stopped.gentle_touchdown.2.wav`,
`ui/text.cul`'s `callouts`). 16-bit mono at 22,050 Hz, each cut to its sound
and brought to the same loudness. `voice.toml` says what each was baked from:
the voice, Piper's version, the level and the text.

They are baked by `just voice` (`tools/voice.cul`), which fetches Piper and the
voice into `~/Projects/.cache/flight-break/voice/` on its first run. A voice
says a line a little differently each time, so the tool bakes only the
phrasings whose text, voice or level moved; `just voice --all` bakes all of
them again. `tests/ui/test_callout_voice.cul` checks that every phrasing has
its WAV, baked from the text it says now, and that none is left over.

## Source and licence

| What | Source | Licence |
|---|---|---|
| The voice | `en_US-mike-medium`, from [rhasspy/piper-voices](https://huggingface.co/rhasspy/piper-voices/tree/7d1912925c997866f80a3948d2122926c87a6058/en/en_US/mike/medium) at commit `7d19129` (2026-11-28; sha256 of the model in `tools/voice.cul`) | the model repository is MIT |
| What it was trained on | the `mike` dataset of [Nabu Casa's voice datasets](https://github.com/OHF-Voice/voice-datasets), recorded for Home Assistant | CC0 1.0 |
| The model it was fine-tuned from | `rdh` (nl_BE, one Flemish speaker), trained on the same project's CC0 datasets | CC0 1.0 |
| The speech engine | [Piper](https://github.com/OHF-Voice/piper1-gpl) 1.8.0 (`piper-tts` on PyPI), with espeak-ng's phonemes | GPL-3.0: run to bake the WAVs and not shipped; what it speaks is not under it |

So the WAVs carry no licence terms of their own and are shipped in the game,
ours as the rest of the game's sounds:

| Files | Licence | Credit |
|---|---|---|
| `*.wav`, `voice.toml` | `reserved` | "The voice: Piper's en_US-mike-medium, trained on the mike dataset of Nabu Casa's voice datasets (https://github.com/OHF-Voice/voice-datasets)" |

The voice's model card asks for nothing more; the dataset's README asks for a
citation of its repository, given above.
