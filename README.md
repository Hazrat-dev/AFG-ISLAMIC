# AFG ISLAMIC: Phase 1

## Build from Termux (GitHub Actions)
    pkg update && pkg install git gh unzip
    termux-setup-storage
    unzip ~/storage/downloads/afg_islamic_phase1.zip -d ~/
    cd ~/afg_islamic
    git init -b main
    git config user.name "YOUR NAME"
    git config user.email "YOUR EMAIL"
    gh auth login
    git add . && git commit -m "Phase 1"
    gh repo create afg-islamic --private --source=. --push
    gh run watch
    gh run download -n afg-islamic-apk -D ~/storage/downloads

## Dependencies
flutter_riverpod, go_router, shared_preferences, flutter_localizations.
Others (sqflite, geolocator, notifications, just_audio, sensors_plus) are added in the phase that uses them.

## Status
- Done (NOT yet compiled or tested): theme, 4 languages, home, settings, navigation, in-app logo, tests, CI.
- Not done: launcher icon, bundled fonts, all Phase 2-8 features, release signing/AAB.
- Pashto, Dari and Arabic wording needs review by fluent speakers.

## Phase 2: Quran (NOT yet compiled or tested)
Update an existing Termux checkout:
    cp -r ~/afg_islamic ~/afg_islamic_backup
    unzip -o ~/storage/downloads/afg_islamic_phase2.zip -d ~/
    cd ~/afg_islamic && git diff --stat && git add . && git commit -m "Phase 2" && git push

### Sources (check terms before publishing)
- Arabic and surah data: quran-json 3.1.2 by Risan Bagja Pradana, CC BY-SA 4.0; text from quranenc.com.
- Dari: M. Anwar Badkhashani; English: Rowwad Center (quranenc.com editions via fawazahmed0/quran-api).
- Pashto: Zakaria Abulsalam (same repository, which lists no original source: license unverified).
- Audio: streamed from everyayah.com (recording licenses unverified).

### Not done
Background playback, offline audio download, translated surah-name meanings in fa/ps, bundled Uthmani font.
