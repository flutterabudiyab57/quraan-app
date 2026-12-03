# Quraan app — shelf, radio, reciter page

`flutter analyze` is clean (Flutter 3.50.1; only `material.dart` deprecation infos on 3.47+). Not run on a device yet. First run:

```bash
# android/ and ios/ are committed (package com.qorraa.quraan)
flutter pub get
flutter analyze
```

## Platform setup for background audio (already applied in android/ and ios/)

**Android** `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```
Inside `<application>`:
```xml
<service android:name="com.ryanheise.audioservice.AudioService"
    android:foregroundServiceType="mediaPlayback" android:exported="true">
  <intent-filter><action android:name="android.media.browse.MediaBrowserService"/></intent-filter>
</service>
<receiver android:name="com.ryanheise.audioservice.MediaButtonReceiver" android:exported="true">
  <intent-filter><action android:name="android.intent.action.MEDIA_BUTTON"/></intent-filter>
</receiver>
```
`MainActivity.kt`: `class MainActivity : AudioServiceActivity()`
(import `com.ryanheise.audioservice.AudioServiceActivity`).

**iOS** `Info.plist`: `UIBackgroundModes` → `audio`.

## Structure
```
lib/core/           dio, router (ShellRoute + MiniPlayer), theme tokens
lib/features/catalog/
  domain/           Reciter, SurahTrack, surah names
  data/             kReciters (10, static), ReciterRepository,
                    sources/: Mp3QuranAudioSource, ManifestAudioSource
lib/features/player/
  audio/            QuranAudioHandler (single player), MediaItem builders
  cubit/            PlayerCubit (global)
  widgets/          MiniPlayer
lib/features/radio/    RadioCubit (screen-scoped), RadioScreen, dial/knob/keys
lib/features/shelf/    ShelfScreen (home), TapeCard, WoodShelf
lib/features/reciter/  ReciterCubit (screen-scoped), ReciterScreen, SurahTile
```

Routes (4 bottom tabs, `StatefulShellRoute.indexedStack`): `/reciters` (shelf) → `/reciters/:id`, `/live` (radio), `/quran-radio`, `/settings`. Mini player sits above the tab bar (`core/router/app_shell.dart`). Full plan: `docs/DESIGN_PLAN.md`.

## Assets still needed from Figma
- `assets/images/reciters/<id>.png` for: refaat, shaashaai, mustafa_ismail, husary,
  minshawi, shuaisha, behairy, banna, abdulbasit, tablawi.
- Exact colours (`AppColors`, `RadioColors`, `kTapeColors`), Arabic font, missing taglines.

## Adding recordings for reciters without an API
Create `assets/audio_manifests/<reciterId>.json`:
```json
{ "tracks": [ { "surah": 94, "url": "https://...", "label": "مقطع قصير" } ] }
```
Only use URLs we have permission to use.
