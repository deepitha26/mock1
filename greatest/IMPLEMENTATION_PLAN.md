# RhymesAndRhythms — Implementation Plan

> **App Name:** RhymesAndRhythms  
> **Proposed Package ID:** `com.example.rhymes_and_rhythms`  
> **Working Folder:** `Source-Code/`  
> **Platforms:** Android & Web (Chrome preview)  
> **Target Audience:** Toddlers (ages 1–5) and parents/caregivers  
> **Status:** Plan awaiting approval (no app code written yet)

---

## 1. Goal (Statement & Outcome)

- **Statement:** **RhymesAndRhythms** is a playful, offline-first nursery rhyme app for toddlers featuring interactive animated characters, playable instrument sounds, bilingual **Tamil and English** songs, synchronized karaoke sing-along lyrics, and simple rhythm tap games.
- **Outcome:** Opening the app brings toddlers straight into a bright, ad-free, login-free Material 3 home with oversized touch targets. Kids can tap expressive characters to dance and giggle, switch effortlessly between Tamil and English rhymes, sing along with word-highlighted karaoke lyrics, jam on 6 musical instruments, and earn joyful stars in two gentle rhythm games—with all songs, sounds, and progress working **100% offline** and persisted locally.

### Toddler UX & Safety Principles
- **Zero friction:** No login, no ads, no external links accessible to toddlers, no fail-state punishment.
- **Oversized hit targets:** All primary interactive controls ≥ **56 × 56 dp** (core play/tap pads ≥ **72 × 72 dp**).
- **Accessible & cozy:** Material 3 Light (sunny daytime) and Dark (gentle bedtime) themes, minimum **4.5:1** text contrast, optional reduced-motion mode, and clear iconography paired with short labels.
- **Parent gate:** Settings and progress reset require a **2-second press-and-hold** (or simple parent math check) so toddlers cannot accidentally wipe data.
- **Bilingual first-class support:** Every song, instrument, and character includes native script + English label, with an optional Tamil transliteration toggle for caregivers learning alongside kids.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation (4 Top-Level Tabs)

| Index | Label | Icon (Outlined / Filled) | Route / Screen | Purpose (1-line) |
| :---: | :--- | :--- | :--- | :--- |
| 0 | **Rhymes** | `Icons.music_note_outlined` / `Icons.music_note` | `HomeScreen` | Playful stage with the active character, language filter (`All` / `தமிழ்` / `English`), featured rhymes, and big colorful song cards. |
| 1 | **Sing** | `Icons.mic_none_outlined` / `Icons.mic` | `KaraokeScreen` | Dancing character stage with synchronized word-highlighted Tamil/English karaoke lyrics, speed/replay/favorite controls, and line jump. |
| 2 | **Play** | `Icons.piano_outlined` / `Icons.piano` | `InstrumentsScreen` | Toddler soundboard with 6 playable instruments (Drum, Xylophone, Bells, Tambourine, Piano, Mridangam) and character sound reactions. |
| 3 | **Games** | `Icons.sports_esports_outlined` / `Icons.sports_esports` | `RhythmGamesScreen` | Two no-fail rhythm mini-games (**Beat Tap Party** and **Copy the Beat**) with pulsing visual cues, sparkle feedback, and star rewards. |

### Secondary / Modal Screens

| Screen | Access Path | Purpose (1-line) |
| :--- | :--- | :--- |
| `CharacterPickerSheet` | Tap character avatar badge on Home / Sing | Choose from 4 interactive companions, preview tap reactions, and view unlocked accessories. |
| `ProgressScreen` | Trophy button in Home app bar | Kid-friendly sticker book & star shelf showing rhymes sung, instruments explored, stars earned, and favorite songs. |
| `SettingsScreen` | Gear icon (protected by parent gate) | Theme mode (`Light` / `Dark` / `System`), default language, Tamil transliteration toggle, volume/mute, reduced motion, and reset progress. |

---

## 3. Data Model & Offline-First Persistence

### Curated Seed Catalog (`lib/data/`)
All content is bundled locally inside the app so it works with zero internet connection:

- **10 Bilingual Nursery Rhymes (5 English + 5 Tamil):**
  - *English (5):* *Twinkle Twinkle Little Star*, *Old MacDonald Had a Farm*, *If You're Happy and You Know It*, *Row Row Row Your Boat*, *Baa Baa Black Sheep*
  - *Tamil (5):* *நிலா நிலா ஓடி வா (Nila Nila Odi Vaa)*, *தோசை அம்மா தோசை (Dosai Amma Dosai)*, *கை வீசம்மா கை வீசு (Kai Veesamma Kai Veesu)*, *ஆனை ஆனை (Aanai Aanai)*, *எலி மேல எலி (Eli Mela Eli)*
  - *(Note: Lyrics and melody cues use traditional/public-domain rhymes or original simplified arrangements; recorded vocal licensing must be verified if added later.)*
- **4 Interactive Characters:**
  - *Kavi* (Peacock — loves Xylophone & Tamil rhymes)
  - *Milo* (Monkey — loves Drum & Rhythm Games)
  - *Bolo* (Baby Elephant — loves Mridangam & action rhymes)
  - *Tara* (Firefly — loves Bells & lullabies)
  - States: `idle`, `tapReact`, `dance`, `sing`, `cheer`, `sleepy`.
- **6 Playable Instruments:**
  - *Drum* (percussion, 3 zones), *Xylophone* (melodic, 6 rainbow bars), *Bells* (melodic, 4 chimes), *Tambourine* (percussion, shake/tap), *Piano* (melodic, 5 big keys), *Mridangam* (traditional Tamil percussion, 2 tones: low/high).

### Core Models (`lib/models/`)

```text
RhymeLanguage      { english, tamil }
CharacterMood      { idle, tapReact, dance, sing, cheer, sleepy }
InstrumentKind     { melodic, percussion }
GameType           { beatTapParty, copyTheBeat }

LyricWord          { startMs: int, endMs: int, text: String }
LyricLine          { startMs: int, endMs: int, textNative: String, textTranslit: String?, words: List<LyricWord> }
BeatCue            { timestampMs: int, laneIndex: int (0..2), instrumentId: String, cueLabel: String }
RhymeSong          { id, language, titleNative, titleTranslit?, bpm, durationMs, themeColorHex, characterId,
                     isLullaby, lyrics: List<LyricLine>, beatMap: List<BeatCue>, melodyNotes: List<MelodyNote> }
CharacterCompanion { id, nameEn, nameTa, speciesEn, speciesTa, colorHex, favoriteInstrumentId,
                     greetingEn, greetingTa, soundEffectId }
InstrumentNote     { id, label, frequencyHz: double, colorHex, assetPath: String? }
Instrument         { id, nameEn, nameTa, kind, colorHex, iconName, notes: List<InstrumentNote> }
RhymeProgress      { songId, playCount, isFavorite, bestStars (0..3), bestScore, lastPlayedIso }
GameSessionResult  { id, gameType, songId?, starsEarned (1..3), beatsHit, totalBeats, playedAtIso }
AppSettings        { themeMode, defaultFilter, showTransliteration, soundEnabled, volume (0..1),
                     reducedMotion, selectedCharacterId, playbackSpeed (0.75 | 1.0 | 1.25) }
```

### Local Persistence (`shared_preferences`, offline-first)
- Uses `shared_preferences` (already present in `Source-Code/pubspec.yaml`).
- Keys (versioned for safe migrations):
  - `rnr.v1.settings` → JSON-encoded `AppSettings`
  - `rnr.v1.progress` → JSON map of `songId -> RhymeProgress`
  - `rnr.v1.sessions` → JSON list of the last **50** `GameSessionResult` items
  - `rnr.v1.instruments_played` → JSON list of explored `instrumentId` strings (for sticker unlocks)
- Storage failures fall back gracefully to in-memory defaults without crashing the app.

### Audio Engine Abstraction
- `AudioService` interface (`playTone(freqHz, durationMs)`, `playInstrumentNote(note)`, `playCharacterChime(characterId)`, `playBeatCue(instrumentId)`, `stopAll()`).
- Runtime implementation generates clean, kid-pleasant PCM/WAV tones (or plays bundled `.wav` assets via `audioplayers` on Android + Web).
- `NoopAudioService` injected in unit/widget tests so automated tests run deterministically with no hardware audio dependency.

---

## 4. Theme (Material 3, Light + Dark) & `lib/` Structure

### Color & Typography System
- **Light Theme (Sunny Playroom):**
  - Primary seed: Playful Coral `#FF7052`
  - Secondary accents: Sunny Mango `#FFB703`, Sky Teal `#00B4A6`, Berry Purple `#7B61FF`, Meadow Green `#2EC4B6`
  - Scaffold background: Warm Cream `#FFFDF7` | Cards: Soft White `#FFFFFF` with `24 dp` rounded corners & subtle tonal border
- **Dark Theme (Cozy Bedtime):**
  - Scaffold background: Soft Night Indigo `#141824` | Cards: Elevated Twilight `#1F263B`
  - Muted high-contrast pastels so bedtime viewing stays calm while preserving ≥ **4.5:1** contrast
- **Typography:** Large, rounded-friendly hierarchy (`displaySmall` / `headlineMedium` for karaoke lyrics, `titleMedium` bold for big button labels); proper Tamil Unicode rendering (`Noto Sans Tamil` bundled or verified system fallback).
- **Motion:** Springy bounce/wiggle animations (`Curves.easeOutBack`) for characters and instruments; honors `AppSettings.reducedMotion`.

### Folder-by-Folder `lib/` Structure

```text
Source-Code/lib/
├── main.dart                          # App entry point, initializes StorageService & AudioService
├── app.dart                           # MaterialApp (M3 light/dark) + 4-tab NavigationBar shell
├── core/
│   ├── constants.dart                 # Sizing tokens (min touch target, radii), storage keys, app strings
│   ├── enums.dart                     # RhymeLanguage, CharacterMood, InstrumentKind, GameType
│   └── result.dart                    # Lightweight result/error wrapper for storage ops
├── data/
│   ├── characters_seed.dart           # 4 interactive companions (Tamil + English metadata)
│   ├── instruments_seed.dart          # 6 instruments with notes/frequencies & colors
│   ├── rhymes_english_seed.dart       # 5 English nursery rhymes with timed lyrics & beat maps
│   └── rhymes_tamil_seed.dart         # 5 Tamil nursery rhymes with Unicode + translit + beat maps
├── models/
│   ├── app_settings.dart              # Immutable settings model + JSON serialization
│   ├── character_companion.dart       # CharacterCompanion model
│   ├── game_session.dart              # GameSessionResult & BeatCue models
│   ├── instrument.dart                # Instrument & InstrumentNote models
│   ├── rhyme_progress.dart            # RhymeProgress & sticker unlock logic
│   └── rhyme_song.dart                # RhymeSong, LyricLine, LyricWord, MelodyNote models
├── providers/
│   └── app_controller.dart            # ChangeNotifier holding settings, progress, active song, character mood
├── routes/
│   └── app_routes.dart                # Named navigation helpers & modal sheet openers
├── screens/
│   ├── home_screen.dart               # Tab 0: Rhymes library, language filter, interactive hero stage
│   ├── karaoke_screen.dart            # Tab 1: Dancing character + synced word-highlighted karaoke player
│   ├── instruments_screen.dart        # Tab 2: 6-instrument playful soundboard + character jam mode
│   ├── rhythm_games_screen.dart       # Tab 3: Hub + gameplay views for Beat Tap Party & Copy the Beat
│   ├── progress_screen.dart           # Sticker book, stars earned, favorites, explored instruments
│   └── settings_screen.dart           # Parent-gated settings (theme, language, translit, volume, reset)
├── services/
│   ├── audio_service.dart             # AudioService interface, synthesized/WAV playback, NoopAudioService
│   ├── rhythm_clock.dart              # Ticker-driven song/game clock supporting pause, seek, speed (0.75x–1.25x)
│   └── storage_service.dart           # Offline-first SharedPreferences JSON persistence
├── theme/
│   ├── app_colors.dart                # Brand palette + per-character/per-instrument accent tokens
│   └── app_theme.dart                 # Material 3 light & dark ThemeData
├── utils/
│   ├── parent_gate.dart               # Simple hold-to-unlock / math prompt helper
│   ├── scoring.dart                   # Gentle toddler hit-window tolerance & 1–3 star calculation
│   └── time_format.dart               # mm:ss formatting & lyric word lookup by timestamp
└── widgets/
    ├── animated_character.dart        # CustomPainter/vector playful mascot reacting to mood & taps
    ├── beat_lane_view.dart            # Falling/pulsing beat rings for Beat Tap Party
    ├── instrument_pad.dart            # Tactile bouncy pad/key with ripple & note label
    ├── karaoke_lyrics_view.dart       # Auto-scrolling line + active word highlight (native + translit)
    ├── language_filter_bar.dart       # Big accessible chips: All / தமிழ் / English
    ├── parent_gate_dialog.dart        # Reusable modal guard for Settings / Reset
    ├── rhyme_card.dart                # Large rounded song card with favorite heart & star badge
    └── star_celebration.dart          # Non-blocking sparkle/star reward overlay
```

*(Note: `Source-Code/lib/theme/app_theme.dart` currently imports `package:material_ui/material_ui.dart` for Flutter 3.50.x compatibility; we will follow the installed SDK's import convention consistently.)*

---

## 5. Milestones (M1 – M6) & Measurable Acceptance Criteria

Each milestone is a self-contained, compiling, commit-ready increment (2 commits per checkpoint per `PROMPT.md`: primary change + `docs(changelog)`).

### Summary Table

| Milestone | Deliverable | Screenshot |
| :--- | :--- | :--- |
| **M1** | Foundation: Theme (M3 light/dark), models, seed data (10 songs, 4 characters, 6 instruments), offline storage, 4-tab shell | `assets/screenshots/02-home-shell.png` |
| **M2** | Interactive Characters & Home Library: animated mascot reactions, picker sheet, Tamil/English filter, favorites | `assets/screenshots/03-home-characters.png` |
| **M3** | Karaoke Sing-Along Player: timed lyric/word highlighting, Tamil Unicode + transliteration toggle, speed/pause/seek, melody playback | `assets/screenshots/04-karaoke-player.png` |
| **M4** | Playable Instruments Soundboard: 6 instruments (incl. Mridangam), real-time tone playback, multi-tap feedback, character jam reactions | `assets/screenshots/05-instruments-soundboard.png` |
| **M5** | Rhythm Mini-Games: *Beat Tap Party* & *Copy the Beat*, gentle hit tolerance, no-fail stars, session history | `assets/screenshots/06-rhythm-games.png` |
| **M6** | Sticker Book, Parent-Gated Settings, Polish & Accessibility: Dark/bedtime mode, reset flow, reduced motion, full offline test pass | `assets/screenshots/07-progress-settings.png` |

---

### M1 — Foundation, Data Models, Offline Storage & 4-Tab Shell
- **Deliverables:** `app_colors.dart`, `app_theme.dart` (M3 light + dark), all models with JSON serialization, seed data (`10` songs, `4` characters, `6` instruments), `StorageService`, `AppController`, `NoopAudioService`, and 4-tab `NavigationBar` shell (`Rhymes`, `Sing`, `Play`, `Games`).
- **Measurable Acceptance Criteria:**
  - `10` songs loaded from seed (`5` `RhymeLanguage.english` + `5` `RhymeLanguage.tamil`), each with non-empty `lyrics` and `beatMap` (`>= 8` beat cues per song).
  - `4` characters and `6` instruments loaded with both English and Tamil display names.
  - `100%` of model classes pass JSON encode → decode round-trip equality unit tests.
  - `StorageService` persists and restores `AppSettings` and `RhymeProgress` across controller re-instantiation, and falls back to defaults on corrupted JSON without throwing.
  - Bottom navigation renders all `4` tabs with labels & icons, each meeting minimum `56 dp` tap height.
  - `flutter analyze` → **0 errors, 0 warnings**; `flutter test` → **≥ 12 passing tests**.
- **Screenshot:** `assets/screenshots/02-home-shell.png`

### M2 — Interactive Characters & Bilingual Home Library
- **Deliverables:** `AnimatedCharacter` widget (6 moods, tap-to-bounce/giggle/sparkle), `CharacterPickerSheet`, `LanguageFilterBar`, `RhymeCard` grid/list, favorite heart toggle, and featured song banner on `HomeScreen`.
- **Measurable Acceptance Criteria:**
  - Tapping the hero character triggers a visible mood change (`idle` → `tapReact` / `cheer`) within **1 frame** (`< 16 ms`) and returns to `idle` after `1.2 s` (or static swap when `reducedMotion == true`).
  - Language filter updates the visible rhyme count accurately: `All` = **10**, `English` = **5**, `தமிழ்` = **5**, plus `Favorites` filter showing exact favorited count.
  - Switching active companion in `CharacterPickerSheet` persists across app restart (verified via widget + storage test).
  - Tapping a favorite heart persists `isFavorite` immediately and reflects in both Home and Karaoke state.
  - All primary buttons/cards have hit targets **≥ 56 × 56 dp**; zero RenderFlex overflow at phone (`360 × 800`), tablet (`800 × 1280`), and Chrome (`1280 × 720`) widths.
  - `flutter analyze` → **0 errors, 0 warnings**; `flutter test` → **≥ 18 passing tests**.
- **Screenshot:** `assets/screenshots/03-home-characters.png`

### M3 — Karaoke Sing-Along Player (Tamil & English)
- **Deliverables:** `RhythmClock` (play/pause/replay/seek, speed `0.75×`, `1.0×`, `1.25×`), `KaraokeLyricsView` (auto-scrolling lines + active word highlight), Tamil Unicode + transliteration toggle, synchronized melody playback via `AudioService`, dancing character synced to song BPM, and song completion counter (`playCount`).
- **Measurable Acceptance Criteria:**
  - Active lyric line & word highlight match the clock timestamp within **±50 ms** across all 10 songs (unit-tested with `time_format.dart` / `RhythmClock`).
  - Toggling Tamil transliteration visibly adds/hides romanized lyrics for all `5` Tamil songs without resetting playback position.
  - Speed selector changes playback rate accurately to `0.75×`, `1.0×`, and `1.25×` (verified in `RhythmClock` unit tests).
  - Pause, resume, replay (resets to `00:00`), and manual line-tap seek all keep lyrics and melody cues synchronized.
  - Reaching song end increments `RhymeProgress.playCount` by `1`, awards a completion star, triggers character `cheer` mood, and persists locally.
  - `flutter analyze` → **0 errors, 0 warnings**; `flutter test` → **≥ 25 passing tests**.
- **Screenshot:** `assets/screenshots/04-karaoke-player.png`

### M4 — Playable Instruments Soundboard & Jam Mode
- **Deliverables:** `AudioService` real-time tone/sound playback (Android + Chrome Web), `InstrumentsScreen` selector for all `6` instruments (`Drum`, `Xylophone`, `Bells`, `Tambourine`, `Piano`, `Mridangam`), `InstrumentPad` bouncy visual feedback + ripple, and companion character bobbing on every tap.
- **Measurable Acceptance Criteria:**
  - All `6` instruments render playable tactile pads (`Drum`: 3 zones, `Xylophone`: 6 rainbow bars, `Bells`: 4 chimes, `Tambourine`: 2 tap/shake pads, `Piano`: 5 keys, `Mridangam`: 2 traditional tones = **22 playable pads total**).
  - Tapping any pad triggers `AudioService.playInstrumentNote` within **1 frame** and displays visual press/ripple feedback (tested with mock `AudioService`).
  - Playing an instrument marks its `id` in persisted `instruments_played` so sticker progress updates accurately (`0/6` → `6/6`).
  - Tapping the companion character inside Play triggers its favorite instrument chime and reaction animation.
  - Every instrument pad meets minimum **64 × 64 dp** touch area for toddler fingers.
  - `flutter analyze` → **0 errors, 0 warnings**; `flutter test` → **≥ 31 passing tests**.
- **Screenshot:** `assets/screenshots/05-instruments-soundboard.png`

### M5 — Rhythm Mini-Games (*Beat Tap Party* & *Copy the Beat*)
- **Deliverables:** `RhythmGamesScreen` hub + playable views for:
  1. **Beat Tap Party:** 3-lane pulsing beat rings synced to any chosen song's `beatMap`.
  2. **Copy the Beat:** 4-pad memory/echo game with progressive rounds (3 → 4 → 5 beat patterns) using instrument sounds.
  - Gentle toddler hit-window tolerance (`±350 ms`), **no game-over screen**, `StarCelebration` reward overlay, and `GameSessionResult` history persistence.
- **Measurable Acceptance Criteria:**
  - Scoring utility awards **3 stars** for `≥ 75%` hits, **2 stars** for `≥ 40%` hits, and **1 encouraging star** for `< 40%` hits (never 0 stars, never fail screen).
  - *Beat Tap Party* spawns beat cues matching the selected song's `beatMap` and records exact `beatsHit / totalBeats`.
  - *Copy the Beat* plays a sequence, unlocks player input only after playback completes, accepts matching taps, gently replays the pattern on a miss, and completes after **3** rounds.
  - Each finished game saves a `GameSessionResult` (list capped at last **50** entries) and updates `RhymeProgress.bestStars` / `bestScore` only when improved.
  - `flutter analyze` → **0 errors, 0 warnings**; `flutter test` → **≥ 39 passing tests**.
- **Screenshot:** `assets/screenshots/06-rhythm-games.png`

### M6 — Sticker Book, Parent-Gated Settings, Accessibility & Release Polish
- **Deliverables:** `ProgressScreen` (total stars, rhymes completed, favorites, `6` instrument stickers, `4` character badges), `ParentGateDialog` (2-second hold / simple math prompt), `SettingsScreen` (theme mode `Light`/`Dark`/`System`, default language, transliteration, volume slider + mute, reduced motion, reset progress), and README/CHANGELOG finalization.
- **Measurable Acceptance Criteria:**
  - Parent gate blocks Settings & Reset until held for **2.0 s** (or correct parent math answer); accidental short taps do not open Settings.
  - Confirming "Reset Progress" clears `progress`, `sessions`, and `instruments_played` back to `0` while keeping user theme/language settings intact (unless full reset selected).
  - `ProgressScreen` displays exact computed totals matching persisted state (stars, completed rhymes, explored instruments `/6`, favorite count).
  - Dark mode and Light mode both pass visual inspection with **≥ 4.5:1** contrast on primary text and lyrics; `reducedMotion == true` disables continuous bounce/sparkle animations.
  - Zero network calls anywhere in app code (100% offline-first verified).
  - Final `flutter analyze` → **0 errors, 0 warnings**; `flutter test` → **≥ 45 passing tests**; Step 5 builds both release `.apk` and `.aab` (size reported, not committed).
- **Screenshot:** `assets/screenshots/07-progress-settings.png`

---

## 6. Verification Checklist (Every Milestone)

For each milestone M1 → M6, run inside `Source-Code/`:

```powershell
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # capture next screenshot in assets/screenshots/
```

Commit workflow (per `PROMPT.md`):
1. Show real `flutter analyze` and `flutter test` output + captured screenshot path.
2. List changed files and ask: `Commit these files?`
3. Wait for explicit reply, then make **2 commits** (primary change + `docs(changelog): record progression for <hash>`) and push to `origin`.

---

## 7. Risks, Setup Blockers & Open Questions

### Existing Environment / Repo Blockers (from Step 1 Audit)
1. **Unresolved Git merge conflicts** in `setup/AGENTS.md`, `setup/COMMIT_COMMAND.md`, `setup/README.md`, and `setup/keylogger/README.md` (must resolve before using OpenCode `/commit`).
2. **SDK paths not on `PATH` / env:** `C:\DevTools\flutter\bin`, `JAVA_HOME=C:\DevTools\jdk\jdk-17.0.21.1+2`, and `ANDROID_HOME=C:\DevTools\android` must be configured before `flutter analyze`, `flutter test`, and Android APK/AAB builds run cleanly. (Duplicate `C:\Android\Sdk` also exists.)
3. **Python missing:** Required for `.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.
4. **Root `.gitignore` gaps:** Does not ignore `*.log`, `apk/*.apk`, or `apk/*.aab` (live keylogger log is currently untracked).
5. **Existing app in `Source-Code/`:** Currently contains `rainwater_calculator` (`com.example.rainwater_calculator`). Must confirm before replacing/renaming to `rhymes_and_rhythms` (`com.example.rhymes_and_rhythms`).
6. **Branch name mismatch:** Repo uses `main`, whereas `PROMPT.md` Step 3 mentions `master`.

### Product & Technical Risks
1. **Cross-platform audio on Chrome Web vs. Android:** Browser autoplay policies require a user gesture before audio plays; tapping Play/any pad satisfies this naturally, and WAV synthesis avoids external audio file bloat. Confirm whether adding `audioplayers` is approved.
2. **Tamil script rendering:** Some minimal Android emulators or Windows environments lack crisp Tamil glyphs unless `Noto Sans Tamil` is bundled as an asset (adds ~200 KB) or verified on target device.
3. **Copyright on lyrics/melodies:** Stick to traditional public-domain Tamil & English rhymes or original simple arrangements; never bundle copyrighted recordings.
4. **Screenshot numbering:** `assets/screenshots/01-app-shell.png` already exists from the template. Confirm whether to keep it and start new screenshots at `02-`, or replace starting from `01-`.
5. **Keylogger scripts mismatch:** `PROMPT.md` expects `build.ps1`/`run.ps1`/`check.ps1` and `logs/.gitkeep`, while this repo runs prebuilt `klog_logger.exe` via `setup/setup.ps1`.
6. **Release signing:** Android release builds currently use debug keys (`signingConfigs.getByName("debug")`); acceptable for prototype APK/AAB, not Play Store publishing.

### Open Questions for Approval
1. **Replace `rainwater_calculator`?** Confirm replacing `Source-Code/` project identity with `rhymes_and_rhythms` (`com.example.rhymes_and_rhythms`).
2. **Audio approach:** Start with clean synthesized instrument/melody WAV tones (zero external copyright risk, fast offline build), with optional slot to drop recorded Tamil/English vocal MP3s later?
3. **Tamil font:** Bundle `Noto Sans Tamil` locally in `Source-Code/assets/fonts/` for guaranteed crisp Tamil karaoke rendering?
4. **Screenshots:** Keep template `01-app-shell.png` and save M1–M6 as `02`–`07`, or overwrite starting at `01`?
5. **Blocker cleanup:** Which conflict side to keep in the 4 `setup/` docs, and should I configure `.gitignore`, `logs/.gitkeep`, and session SDK env vars before Step 3?
