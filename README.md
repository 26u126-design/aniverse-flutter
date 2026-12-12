# AniVerse Desktop (Flutter / Dart)

An ad-free **Anime Streaming & Manga Reader** desktop application written in **Dart / Flutter**, matching the clean desktop `NavigationRail` architecture inspired by `unyo-app` and porting all legal **AniVerse** features.

## Included Modules

- **`lib/main.dart`** — Material 3 dark theme & responsive desktop `NavigationRail` shell (`Home`, `Watch Room`, `Manga`, `Free Streams`, `All Genres`, `Schedule`, `Watchlist`, `Downloads`, `Plugins`).
- **`lib/models/models.dart`** — Strongly typed `AnimeItem`, `MangaItem`, `EpisodeItem`, `SkipTimes`, `SourcePlugin`, `DownloadItem`, `AppColors`, 12 supported languages, and all genres.
- **`lib/services/anilist_service.dart`** — Live **AniList GraphQL API** for Anime & Manga + open-license animation library & offline fallback.
- **`lib/services/aniskip_service.dart`** — Live **AniSkip v2 API** for OP/ED skip timestamps.
- **`lib/services/archive_service.dart`** — Live **Internet Archive** `.mp4` search/metadata API + Official Free YouTube Anime Channels (`Muse India`, `Muse Asia`, `Ani-One Asia`, `GundamInfo`, `TMS Anime`, `Crunchyroll`).
- **`lib/services/storage_service.dart`** — Persistent `SharedPreferences` storage for Watchlist, Watched Episodes, Plugins, Downloads, Language, and `SUB`/`DUB`.
- **`lib/screens/`** — Full desktop screens including **Watch Room**, **Manga Hub**, **Ad-Free Manga Reader** (`Vertical` / `Single` / `Double`, `RTL`/`LTR`, zoom, local image folder loader), **Free Streams**, **All Genres**, **Schedule**, **Watchlist**, **Downloads**, and **Plugins**.

## Setup & Run on Windows

> Note: Flutter was not detected on this machine's `PATH`. Install it once, then run the app:

```powershell
# 1. Install Flutter SDK (via winget or https://docs.flutter.dev/get-started/install/windows)
winget install --id Google.Flutter -e

# 2. Generate Windows desktop runner files in this folder
cd "c:\Users\MUKUNTH S.K\Downloads\gdg itech\aniverse_flutter"
flutter create --platforms=windows .

# 3. Install dependencies & run
flutter pub get
flutter run -d windows
```

For macOS or Linux:

```bash
flutter create --platforms=macos,linux .
flutter pub get
flutter run -d macos   # or -d linux
```

## Optional: Build a Windows `.exe` Release

```powershell
flutter build windows --release
```
The compiled executable will be at `build\windows\x64\runner\Release\`.
