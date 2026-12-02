# Changelog

All notable changes to this project will be documented in this file.

## [0.2.9] - 2026-12-02

### Changed

- No changes to the app. This release checks the automated Homebrew update.

## [0.2.8] - 2026-12-02

### Fixed

- Restored live playback and now-playing information after GDS.FM moved to a new streaming server.

## [0.2.7] - 2026-10-30

### Added

- A "Become a Member" item in the menu opens the GDS.FM membership page.

## [0.2.6] - 2026-10-30

### Added

- Install with Homebrew: `brew install jorisnoo/tap/gds-fm`.

### Changed

- While playing, the artist and track now come from the stream itself, so the menu, tooltip and Now Playing change with the music instead of up to a minute later.
- The menu now updates while it is open when the track or playback state changes.

### Fixed

- Clicking the current track with Apple Music selected now opens the best matching song in the Music app. The Music app ignored the search link it opened before.
- Tracks with characters such as `&` or `+` in their names are now searched correctly on Apple Music and Tidal.

## [0.2.5] - 2026-10-25

### Fixed

- Show the current artist and track again. GDS.FM now relays most programming as a webstream, which only reports an "Artist - Title" string; the player now reads it.
- Quitting the app no longer hangs or misbehaves while an update is being installed.
- The app-closed analytics event is now sent before the app quits instead of being lost.

### Changed

- Updates now use AppUpdater's shared update controller: the app checks on launch and about every 24 hours, downloads updates silently and installs them on quit. "Check for Updates" offers "Restart Now" or "Install on Quit" when an update is available.
- Switched analytics to the upstream aptabase-swift 0.4.0 package.

## [0.2.4](https://github.com/jorisnoo/GDSPlayer/releases/tag/0.2.4) (2026-05-04)

### Features

- add automatic reconnection with exponential backoff and network monitoring ([a82a885](https://github.com/jorisnoo/GDSPlayer/commit/a82a885658197fea545d2c06180ea7903488c2d8))

### Bug Fixes

- update Analytics to match latest Aptabase SDK API changes ([4ffe527](https://github.com/jorisnoo/GDSPlayer/commit/4ffe527de1fe59de829b3cae5763839e28ba1353))
## [0.2.3](https://github.com/jorisnoo/GDSPlayer/releases/tag/0.2.3) (2026-02-12)

### Features

- add heartbeat, playback started/stopped analytics events ([9b66673](https://github.com/jorisnoo/GDSPlayer/commit/9b66673aa5e8a6815dbc5c5d4055f72a9159284a))

### Continuous Integration

- add Xcode Cloud post-clone script to sync version from Git tags ([aac5bdb](https://github.com/jorisnoo/GDSPlayer/commit/aac5bdb71068ee66284ca11f7013820dcaaa182e))

### Chores

- pin AppUpdater dependency to semver 3.0.0 instead of develop branch ([8aabd7d](https://github.com/jorisnoo/GDSPlayer/commit/8aabd7d47043d29f603ee94a5baf134b55b1f108))
## [0.2.2](https://github.com/jorisnoo/GDSPlayer/releases/tag/0.2.2) (2026-02-09)

### Features

- track app_closed analytics event before termination ([8fe37b4](https://github.com/jorisnoo/GDSPlayer/commit/8fe37b41a0ea0038d12fcf5c4eb1b00e69e26047))
- show now-playing info as status bar tooltip ([766c7f4](https://github.com/jorisnoo/GDSPlayer/commit/766c7f4b8d088b787245d54adad58b0c1fc8e49f))
## [0.2.1](https://github.com/jorisnoo/GDSPlayer/releases/tag/0.2.1) (2026-02-07)

### Features

- add click-to-play preference for status bar item ([d2b7f3b](https://github.com/jorisnoo/GDSPlayer/commit/d2b7f3bc435841be43fec47fcaf4babf8feb87e8))

### Bug Fixes

- flush analytics events immediately after tracking ([537b88f](https://github.com/jorisnoo/GDSPlayer/commit/537b88f5b22d2c6e9a85f39f484d0b38acdf211b))
## [0.2.0](https://github.com/jorisnoo/GDSPlayer/releases/tag/0.2.0) (2026-02-06)

### Features

- replace custom analytics with Aptabase SDK ([53ef319](https://github.com/jorisnoo/GDSPlayer/commit/53ef3191070855272b23fe8635f0b4bdd7157bc7))
- replace plausible ([146fdfb](https://github.com/jorisnoo/GDSPlayer/commit/146fdfbf7571f5f3444e5fffcdd29744cba6d07c))
- remove plausible events ([553b36a](https://github.com/jorisnoo/GDSPlayer/commit/553b36a4d65e6b29dd3a0cd1917c9305da309de9))

### Documentation

- cleanup changelog ([ae2bd34](https://github.com/jorisnoo/GDSPlayer/commit/ae2bd347135640113643dc59c2dfd58488ac55db))
## [0.1.8](https://github.com/jorisnoo/GDSPlayer/releases/tag/0.1.8) (2026-01-26)

Initial Release.
