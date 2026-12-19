# audio/data/voice

The instructor's callouts, a folder a language (`en/`, `ja/`): one WAV for
each phrasing of that language's text table's `callout` (`ui/i18n/en.toml`,
`ui/i18n/ja.toml`), named by its scene and its place among the scene's
phrasings (`start.0.wav`, `stopped.gentle_touchdown.2.wav`, `ui/text.cul`'s
`callouts`). 16-bit mono at 22,050 Hz, each cut to its sound and brought to
the same loudness. Each folder's `voice.toml` says what its WAVs were baked
from: the voice, Piper's version and the packages beside it, the level and
the text.

They are baked by `just voice` (`tools/voice.cul`), for each language
`tools/voices.toml` names a voice for, which fetches Piper and the voices
into `~/Projects/.cache/flight-break/voice/` on its first run. A voice says a
line a little differently each time, so the tool bakes only the phrasings
whose text, voice or level moved; `just voice --all` bakes all of them again.
`tests/ui/test_callout_voice.cul` checks that the folders are the languages
`tools/voices.toml` names, that every phrasing has its WAV, baked from the
text it says now, and that none is left over. A language with no folder is
said in English's voice; one that has its own may be said in English's too,
as the player chooses on the title.

## Source and licence

| What | Source | Licence |
|---|---|---|
| English's voice | `en_US-mike-medium`, from [rhasspy/piper-voices](https://huggingface.co/rhasspy/piper-voices/tree/7d1912925c997866f80a3948d2122926c87a6058/en/en_US/mike/medium) at commit `7d19129` (2026-11-28; sha256 of the model in `tools/voices.toml`) | the model repository is MIT |
| What it was trained on | the `mike` dataset of [Nabu Casa's voice datasets](https://github.com/OHF-Voice/voice-datasets), recorded for Home Assistant | CC0 1.0 |
| Japanese's voice | `ja_JP-kokoro-medium`, from [rhasspy/piper-voices](https://huggingface.co/rhasspy/piper-voices/tree/890beba2eedb4aa016bdea94cd4f8b0b47dfd359/ja/ja_JP/kokoro/medium) at commit `890beba` (2026-12-17; sha256 of the model in `tools/voices.toml`) | the model repository is MIT |
| What it was trained on | the [Kokoro Speech Dataset](https://github.com/kaiidams/Kokoro-Speech-Dataset) (v1.1 small): LibriVox's readings of public-domain Japanese books | CC0 1.0 (public domain) |
| The model both were fine-tuned from | `rdh` (nl_BE, one Flemish speaker), trained on the same project's CC0 datasets | CC0 1.0 |
| The speech engine | [Piper](https://github.com/OHF-Voice/piper1-gpl) 1.8.0 (`piper-tts` on PyPI), with espeak-ng's phonemes, and for Japanese [pyopenjtalk-plus](https://pypi.org/project/pyopenjtalk-plus/) 0.4.1.post11's (Open JTalk) | GPL-3.0, and BSD and MIT: run to bake the WAVs and not shipped; what they speak is not under them |

So the WAVs carry no licence terms of their own and are shipped in the game,
ours as the rest of the game's sounds:

| Files | Licence | Credit |
|---|---|---|
| `en/*.wav`, `en/voice.toml` | `reserved` | "The voice: Piper's en_US-mike-medium, trained on the mike dataset of Nabu Casa's voice datasets (https://github.com/OHF-Voice/voice-datasets)" |
| `ja/*.wav`, `ja/voice.toml` | `reserved` | "The Japanese voice: Piper's ja_JP-kokoro-medium, trained on the Kokoro Speech Dataset (https://github.com/kaiidams/Kokoro-Speech-Dataset)" |

The voices' model cards ask for nothing more; the datasets' READMEs ask for
a citation of their repositories, given above.
