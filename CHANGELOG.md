# Changelog

All notable changes to Steam Achievement Localizer will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.10.5] - 2026-12-02

### Fixed

- Version bump scripts now update only the top-level `VERSION` assignment in `setup.py`, preserving its `APP_VERSION` parser.

### Changed

- Linux AppImages now use PyInstaller, with one packaging script shared by local builds and GitHub Actions.
- AppImages use zstd compression supported by the AppImage packaging tool, which retries in extract-and-run mode when native execution fails.
- The bundled Steam game catalog is XZ-compressed while retaining offline lookup across platforms.
- Linux and macOS bundles exclude unused Qt modules and payloads; Linux builds also trim unused Qt translations and strip debugging symbols.
- Windows release ZIP packages use maximum compression.

### Infrastructure

- Windows, Linux, and macOS builds run in parallel. After all succeed, the workflow creates or updates a draft GitHub release containing the three platform packages; it does not publish automatically or overwrite a published release.
- Manual branch-preview builds package the selected branch commit and create a uniquely tagged draft for pre-merge testing.
- macOS package metadata and Windows executable version metadata are generated from `APP_VERSION`.

## [0.10.4] - 2026-12-02 - deleted

### Fixed

- Hidden achievement descriptions no longer gain a trailing semicolon when the Steam schema stores the hidden flag as an integer.
- Achievement icons now load from Steam’s current image URL, including all ten icons in *Funeral for the Sun*.

### Infrastructure

- The version bump workflow now starts the Windows, Linux, and macOS release workflow for the tag it just pushed. If GitHub rejects the build request, the version bump workflow reports the failure.

## [0.10.3] - 2026-11-11
### Changed
- **Startup Cleanup**: On first launch after updating, clear cached Steam game names and achievement icons, and remove this app's legacy generic binary-file association from user-level Linux desktop settings.

### Fixed
- **Memory**: Delete old table cell widgets when rebuilding the table, load the Steam app-name cache only when needed, and limit undo/redo history to 1,000 actions, clearing it when switching or deleting files.
- **Linux Packaging**: Stop registering the app as a handler for all `application/octet-stream` files, which could open extra localizer windows when launching some games or Steam.

## [0.10.2] - 2026-11-10
### Fixed
- **Binary Parser**: Numeric-keyed schema records are now split at their `name` markers instead of at every numeric value, allowing current Steam achievement schemas to parse correctly.

## [0.10.1] - 2026-11-08
### Fixed
- **Binary Parser**: Achievement names stored as int32 `english` values (for example, `777`) are now parsed correctly and kept separate from string descriptions.

## [0.10.0] - 2026-08-18
### Added
- **Schema Rebase**: When saving to the Steam folder, the app now compares the version of the edited file with the schema currently in `appcache/stats`. On mismatch it offers to rebase translations onto the fresh schema, matching achievements **by key** (survives added/removed/renamed achievements) and reporting transfer statistics. This fixes localizations being silently overwritten by Steam: the client re-downloads the schema on every game launch whenever the local `version` field differs from the server one (the file content/CRC is not checked — verified experimentally against the live Steam client).
- **Localization**: Added English/Ukrainian/Polish strings for the version-mismatch dialog and rebase summary.
- **Localization**: Added Simplified Chinese (简体中文) UI translation, README.zh and `schinese` support in the language list — thanks @luoxiaogaung (#18). `schinese` is no longer excluded from parsing, so Simplified Chinese achievement texts now appear as an editable column.

### Fixed
- **Binary Parser**: `get_version()` now also reads the new schema format (Steam, Feb 2026+) where `version` is stored as an int32 (`\x02version\x00`) instead of a string. Previously the UI showed "UNKNOWN" for all newly downloaded schemas.
- **Data Integrity**: `replace_lang_in_bin` now uses the in-memory data the table was parsed from instead of re-reading the file from disk. If Steam had re-downloaded the schema (different version) between loading and saving, index-based replacement could silently assign texts to wrong achievements.

## [0.9.2] - 2026-04-29
### Fixed
- **Themes**: Fixed theme switching not updating table row background colors — `update_row_colors()` is now called after every theme change.
- **Themes**: Fixed theme switching not refreshing the "File Search" section header button style.

### Infrastructure
- **CI/CD**: Switched AppImage tooling from legacy `AppImage/AppImageKit` to the official successor `AppImage/appimagetool` v1.9.1. Produced AppImages now use a runtime with FUSE 3 support while remaining backward-compatible with FUSE 2.
- **CI/CD**: Replaced `fuse` with `fuse3` in Ubuntu CI system dependencies (`fuse3` breaks `fuse` on Ubuntu 22.04). `libfuse2` is kept for AppImage runtime backward compatibility.


## [0.9.1] - 2026-03-26
### Fixed
- **Steam Integration**: Fixed process handling for killing and starting Steam on Linux, especially within an AppImage (now properly strips `LD_LIBRARY_PATH` and `QT_PLUGIN_PATH` to prevent Steam crashes).
- **Steam Integration**: Fixed UI freeze during Steam restart. The restart logic now runs in an asynchronous background thread (`QThread`) with a responsive UI message in the status bar.
- **Steam Integration**: Refactored Linux restart logic to smartly detect and support Flatpak, Snap, and Native Steam installations, including a robust 10-second graceful shutdown loop before force-killing.
- **Icons**: Fixed an issue where the last fields in chunks using the old format were silently skipped due to lacking trailing null bytes, which caused achievement icons to not render.
- **Icons**: Added stripping of invisible formatting characters (like `\x08` and `\r\n`) from extracted icon hashes.
- **Networking**: Updated `HTTPClient` User-Agent to masquerade as a standard browser. This bypasses Cloudflare CDN blocks (HTTP 403 or Captchas) when downloading missing app icons in Linux builds.


## [0.9.0] - 2026-02-02
### Added
- **Binary Parser**: Added smart detection and support for parsing parallel chunk structures using numeric keys (0, 1, 2...) when standard 'bit' delimiters are missing, improving compatibility with various file formats.

## [0.8.26] - 2026-02-02
### Added
- **UI**: Added a "Store" button to the main window that opens the Steam store page for the currently loaded game.
- **Localization**: Added translations for the new store button in English, Ukrainian, and Polish.

### Changed
- **UX**: Updated "Open in Steam Store" links (both in main window and game list) to use the `steam://` protocol, opening directly in the Steam client instead of the web browser.
- **UI**: Redesigned "File Search" header, replacing the previous checkbox-style toggle with a standard push button for improved consistency and theming.

## [0.8.25] - 2026-01-18
### Added
- **Drag & Drop**: Added support for dragging and dropping CSV files to import translations or auto-load games.
- **Networking**: Added `HttpClient` for centralized and robust HTTP handling.

### Changed
- **CSV**: Updated export format signatures (headers) to include `game_id` for better compatibility.
- **UI**: Changed table language headers format to "**Native (English)**" (e.g., "Українська (Ukrainian)") with improved capitalization.
- **UX**: Unified the import success message to include game loading confirmation and import statistics.
- **UX**: Enhanced Drag & Drop overlay to display the specific game name and ID when auto-loading from CSV.

### Fixed
- **UI**: Fixed an issue where newline characters in headers were displayed as literal text (e.g., "Language\n(Native)").

## [0.8.24] - 2026-01-02
### Added
- **UI**: Added a context menu to the game list dialog with a "Copy" option.

### Changed
- **UI**: The game list in the "Find by name" dialog is now read-only to prevent accidental edits.

### Fixed
- **File Manager**: Fixed a bug that caused the application to freeze when opening a file in the file manager.
- **Data Integrity**: Fixed an issue where old data was restored after changing the interface language.
- **UI**: Optimized the "Find by name" dialog behavior to close immediately after selection, preventing window focus confusion.
- **Themes**: Fixed the alignment of group box titles in the "Dark Femboy" theme.

## [0.8.23] - 2026-01-02
### Added
- **UI**: Added "Find by name" button to the main window for quick access to the game list.
- **UI**: Added total file count display in the game list dialog.
- **UX**: Added support for double-clicking a game row to select it immediately.
- **Shortcuts**: Added keyboard shortcuts: `Ctrl+O` for game list and `Ctrl+R` for restarting Steam.
- **Localization**: Added translations for new UI elements (English, Ukrainian, Polish).

## [0.8.22] - 2026-01-01
### Changed
- **Export**: Export dialogs now automatically suggest a filename based on the current game name (e.g., "Cyberpunk 2077.csv").
- **UI**: Removed the 'icon' column from the Export/Import combination dialogs to prevent accidental selection.
### Fixed
- **Icons**: Fixed an issue where achievement icons were replaced by their file hash string after CSV imports or language changes.
- **Safety**: Added a safeguard to strictly prevent the 'icon' column from being overwritten during CSV imports.

## [0.8.21] - 2025-12-28
### Added
- **Shortcuts**: Added keyboard shortcuts for saving: `Ctrl+S` (Save to Steam) and `Ctrl+Shift+S` (Save As / Manual Save).
### Fixed
- **Auto-Updater**: Restored proper changelog fetching logic and fixed the issue where the release body was being used incorrectly.

## [0.8.20] - 2025-12-28
### Changed
- **Auto-Updater**: The application now explicitly asks for confirmation ("Yes" to restart and install, "No" to wait) after downloading an update.
- **Auto-Updater**: Now fetches and displays the full changelog history from GitHub for all missed versions instead of just the latest release notes.
- **UI**: Increased the update dialog size for better readability of release notes.
### Added
- **Localization**: Added English, Ukrainian, and Polish translations for the new update confirmation dialog.

## [0.8.19] - 2025-12-28

### Changed
- **Steam Logic**: Improved restart functionality to check if Steam is running before attempting to restart.
- **Localization**: Updated binary deletion confirmation dialog to explicitly show the game name.
- **Localization**: Refined error messages for rate limits and failed fetches to be more precise ("game names" instead of "games").

## [0.8.18] - 2025-12-27

### Added
- **Restart Steam**: Added functionality to restart the Steam client directly from the application via the File menu or Save confirmation dialog.
- **Localization**: Added translation keys for the new restart functionality in English, Ukrainian, and Polish.

### Fixed
- **AppImage**: Fixed "Open in Steam Store" button functionality on Linux AppImage builds by sanitizing the environment variables before launching the browser.

## [0.8.17] - 2025-12-25

### Fixed
- **Auto-Updater**: Fixed an issue where the auto-updater would not initialize or show update notifications on startup.
- **Icon Loader**: Fixed a bug where the icon loading progress bar would not disappear, and issues with loading icons and game names.
- **Localization**: Added Polish and Ukrainian translations for "games could not be fetched" and rate limit messages in `UserGameStatsListDialog`.
- **Safety**: Added fallback for `requests` import in `game_name_fetch_worker.py` and `user_game_stats_list_dialog.py` to prevent crashes on systems with missing dependencies.

## [0.8.16] - 2025-12-25

### Fixed
- **Performance**: Resolved an issue causing excessively long loading times for achievement icons.
- **Icons**: Optimized asynchronous icon loading to prevent UI delays.

## [0.8.15] - 2025-12-24

### Added
- **Icons**: Added achievement icon support with local caching and display in table.
- **Icons**: Added "Load achievement icons" toggle in File menu and startup dialog.
- **UI**: Added dynamic window title showing the currently loaded game name.
- **Game List**: Added "Open in Steam Store" and "Open in File Manager" buttons to game list dialog.

### Changed
- **UI**: Enhanced "Get Achievements" buttons visibility (bold, default action).
- **UI**: Implemented theme-aware zebra striping for achievement rows to improve readability.
- **UX**: Improved progress bar text formatting to eliminate duplicate counters.

### Fixed
- **Safety**: Binary file saving now prevents overwriting of `icon` and `icon_gray` columns, preserving original file hashes.
- **Performance**: Optimized icon loading to prioritize local cache and skip network requests when possible.

## [0.8.14] - 2025-12-24

### Added
- **Auto-Updater**: Added automatic update check on application startup

### Fixed
- **Auto-Updater**: Fixed AppImage path detection using `APPIMAGE` environment variable (was showing "Not running as AppImage" error)

## [0.8.13] - 2025-12-24

### Added
- **Game List Dialog**: Added "Open in Steam Store" button to open game's Steam Store page in browser
- **Game List Dialog**: Added "Open in File Manager" button to open achievements file folder
- **Translations**: Added new UI strings for Steam Store and File Manager buttons (English, Ukrainian, Polish)
- **Translations**: Added tooltips for new buttons in all supported languages

### Fixed
- **Linux Build**: Fixed `ModuleNotFoundError: No module named 'requests'` in Nuitka builds by adding `--include-package=requests` to build configuration
- **SSL Certificates**: Fixed SSL certificate verification errors in Linux builds by ensuring `certifi` package data is properly bundled
- **GitHub Actions**: Added `ca-certificates` to system dependencies for reliable SSL support in CI builds
- **Localization**: Fixed merge conflict errors in `lang_en.json` (incorrect "Pomoc" translation)
- **Localization**: Removed duplicate keys and tooltip entries in `lang_pl.json`

### Changed
- **Build System**: Updated local Linux build script (`build_linux_local.sh`) to use Python 3.12 explicitly
- **CI/CD**: Enhanced GitHub Actions workflow with certifi verification checks
- **Build System**: Added `.gitignore` entry for `SteamAchievementLocalizer.AppDir/` temporary build directory

## [0.8.12] - 2025-12-18

### Added
- Auto-updater plugin for automatic updates.

### Changed
- **Auto-updater**: Migrated from `urllib` to `requests` library for better SSL/HTTPS handling in AppImage and macOS builds.
- **Steam API**: Migrated Steam game name fetching from `urllib` to `requests` for improved reliability.
- Updated build workflow procedures in GitHub Actions.

### Fixed
- **Linux/macOS**: Fixed SSL certificate verification issues by using `requests` library which has superior certificate management.
- Import urllib.request for Nuitka and py2app builds.

## [0.8.11] - 2025-12-18

### Added
- Game name fetching worker for async Steam game name fetching (`game_name_fetch_worker.py`).
- Steam API all game names cache file (`steam.api.allgamenames.json`).
- Progress bar to status bar for visual feedback during long Steam API operations.
- Batch progress tracking for loading multiple games from Steam API.
- Progress helper methods: `show_progress()`, `update_progress()`, `hide_progress()`.
- `get_steam_game_name_without_progress()` method for batch operations.
- Progress dialog plugin to build configuration.

### Changed
- Updated Ukrainian, English, and Polish localization files.
- Updated binary parser, drag-drop overlay, and user stats dialog.
- Calculate total count before loading to show accurate progress (e.g., "Loading 1/101").
- Updated tooltips to warn about internet requirement for Steam API names.
- Updated setup.py and plugin initialization.

### Fixed
- Fixed infinite recursion in `load_json_with_fallback`.
- Fixed `force_manual_path` flag handling.

### Removed
- Removed `progress_dialog.py` (replaced with new implementation).

## [0.8.10] - 2025-12-17

### Fixed
- **Critical**: Fixed `gamename()` and `version()` functions re-reading files instead of using already loaded data, causing incorrect game information display when switching between manual and Steam ID file loading modes.
- Fixed Game ID field being overwritten when loading files manually. Game ID from manual files is now stored separately in `manual_file_game_id` variable.
- Fixed "Available Files" dialog not resetting `force_manual_path` flag on parent window, causing wrong file to be loaded after selecting game from dialog.
- Fixed "Get Achievements" button not resetting `force_manual_path` flag when loading by Game ID, potentially loading wrong file after manual file selection.

## [0.8.9] - 2025-12-16

### Changed
- Updated build workflow procedures in GitHub Actions.
- Refined build metadata and versioning configuration.
- Changed author name in LICENSE file to Latin characters for better compatibility.

### Fixed
- Fixed duplicate "unsaved changes" prompt appearing multiple times when loading files via drag-and-drop.

## [0.8.8] - 2025-12-16

### Fixed
- Fixed row height explosion on save when hidden columns are present.
- Fixed file manager not opening on Linux Nuitka builds by clearing `LD_LIBRARY_PATH`.
- Removed debug print from highlight delegate.

## [0.8.7] - 2025-12-12

### Changed
- Universalized column control and automated language mapping.
- Implemented dynamic mandatory column determination based on selected translation language.
- Automated `ui_to_steam_lang` mapping using available locales.
- Updated UI builder to respect dynamic mandatory columns.
- Changed storage logic to save `VisibleColumns` instead of `HiddenColumns`, with automatic migration.
- New columns in games are now automatically visible.
- Added "Select All" / "Deselect All" buttons to columns menu with translations (ua, en, pl).
- Tools menu is now macOS-only; Windows/Linux have stats action directly in menubar.
- Changed icon for find/replace action in context menu.

### Fixed
- Fixed formatting in `_create_about_action` method.
- Fixed row heights skipping hidden columns during calculation.

## [0.8.6] - 2025-12-09

### Changed
- Removed system language dependency; default fallback is now Ukrainian.
- Refactored CSV error handling for localization.
- Added and fixed Ukrainian translations.
- Prepared diagnostics for Linux file manager opening.

## [0.8.5] - 2025-12-09

### Fixed
- Fixed crash on save due to missing `context_lang_combo` attribute (now uses `translation_lang_combo` with fallback).

## [0.8.4] - 2025-12-08

### Added
- Full macOS support with native menu bar integration
- py2app build system for macOS application packaging
- ContextMenuManager plugin for unified context menus with icons

### Changed
- Updated about message with new contributors in Polish and Ukrainian localizations

## [0.8.3] - 2025-12-05

### Fixed
- Themes not working on Windows
- Windows build switched from Nuitka to PyInstaller for better compatibility
- ICU libraries bundling for Qt on Windows

## [0.8.2] - 2025-12-03

### Added
- Tooltips for all interactive UI elements
- Status bar showing application state and messages
- Help dialog with documentation
- Collapsible file search section for cleaner UI
- Steam game names database for auto-detection of games
- System accent color handling for theme highlights
- Accent color selection feature with localization support
- CHANGELOG.md for tracking version history

### Changed
- **Build System**: Switched from single executable (onefile) to ZIP archive for Windows
- **Build System**: Switched to AppImage for Linux distribution  
- **Build System**: Include all assets (themes, locales, game database) in builds
- Major UI improvements and plugin restructuring
- Enhanced user feedback system
- Improved search function
- License change

### Fixed
- Various bug fixes and stability improvements
- Plugin restructuring fixes

## [0.8.1]

### Added
- Collapsible file search section for cleaner UI
- Tooltips for all interactive elements
- Status bar showing application state
- Help dialog with documentation
- Plugin-based architecture improvements

### Changed
- Refactored UI components into separate plugins
- Improved file search functionality
- Enhanced user feedback system

## [0.8.0]

### Added
- Steam game names database for auto-detection
- Theme management system with multiple themes:
  - System (follows OS accent color)
  - Dark
  - Light  
  - Catppuccin Mocha
  - Femboy
  - Dark Femboy
- Accent color selection feature
- File manager plugin
- Steam integration plugin
- Language codes plugin
- UI builder plugin

### Changed
- Major plugin restructuring
- Translation controls now only show for English UI

## [0.7.8]

### Added
- Dynamic locale loading system
- Polish localization (lang_pl.json)
- Ukrainian localization (lang_ua.json)

### Changed
- Improved Steam language codes and mappings
- Better font application logic

## [0.7.7]

### Added
- Find and Replace dialog
- Context language dialog
- User game stats list dialog
- Highlight delegate for search results
- CSV handler plugin
- Binary parser plugin

### Changed
- Improved overall stability
- Better error handling

## [0.7.6]

### Added
- Initial public release
- Binary file parsing for Steam achievement files
- CSV import/export functionality
- Multi-language UI support
- Windows and Linux support

---

For older versions, see the [GitHub Releases](https://github.com/PanVena/SteamAchievementLocalizer/releases) page.
