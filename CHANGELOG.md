# Changelog

All notable changes to **FP Bag Badges — DaylightUI Plugin** are documented in this file.

## [1.3.2] - 2026-12-16

### Added
- **Options Banner & Gradient Styling:** Added custom gradient banner artwork (`AuroraGlow.tga`) and stylized header/rail text branding in the DaylightUI options panel.
- **Packager Manual Changelog Config:** Configured `.pkgmeta` to use `CHANGELOG.md` for CurseForge releases.

### Changed
- **API Integration Update:** Updated settings synchronization to use DaylightUI's API `For(PLUGIN_ID).Set` method.
- **Slash Command Feedback:** Refined `/fpbags` chat feedback message prefix and behavior.
- **Settings Layout:** General and Category Colors sit side by side; category rows use DaylightUI text and card colors.

## [1.3.1] - 2026-12-15

### Added
- **Vendor Fallback Option:** Added a configurable **Vendor fallback** toggle (enabled by default) and a distinct `V!` badge category for items with low Auction House sell-through or deposit risk (`slowVendor` / negative `slowWorth`).
- **Documentation & Screenshots:** Added detailed feature documentation and screenshots illustrating vendor fallback behavior and settings.

### Changed
- **Suggested Action Logic:** Updated valuation logic in `Core.lua` to factor in item sell-through and deposit risk against AH net return when vendor fallback is active.

## [1.3.0] - 2026-12-15

### Added
- **GitHub Actions Release Workflow:** Added automated packaging and CurseForge publishing workflow via BigWigsMods packager.
- **Media Asset Restructuring:** Added standard addon icon and reorganized media assets under `Media/` folder.

### Changed
- **Asset Paths:** Updated TOC IconTexture path and README image references to point to packaged `Media/` assets.
- **Documentation Requirements:** Clarified DaylightUI and DaylightUI_Bags module requirements in the README.

## [1.2.2] - 2026-12-14

### Documentation
- Updated the README to match the packaged addon folder and `.toc` filename.
- Documented the current Baganator corner-widget integration, DaylightUI settings page, SavedVariables, refresh fallback, requirements, and slash commands.

> The packaged source identifies version `1.2.2`, but does not include release notes or source history explaining code changes specific to this version.

## [1.2.0] - 2026-12-14

### Added
- **DaylightUI Plugins Menu Integration:** Registered the addon as a native plugin and module under **DaylightUI → Plugins → Forever Profiteer Badges**, replacing the standalone popup configuration window.
- **Badge Text Size Slider:** Added a font size setting constrained to `8px`–`18px` with bag refresh on change.
- **Per-Category Color Pickers:** Added custom color swatches with live preview tags (`[AH]`, `[DE]`, `[V]`, `[K]`) inside the DaylightUI options page.

### Changed
- Updated addon dependencies to include `DaylightUI` alongside `DaylightUI_Bags` and `ForeverProfiteer`.

## [1.1.0] - 2026-12-14

### Added
- Configurable badge corner placement (`Top Left`, `Top Right`, `Bottom Left`, `Bottom Right`).
- Per-action color customization backed by `DaylightUIFP_DB` SavedVariables.

### Fixed
- Corrected `Baganator.API:RegisterCornerWidget` argument order (`id, onUpdate, onInit, position`) to match DaylightUI's `Plugins.lua` implementation so badges render reliably on bag slots.
- Rendered the badge directly on a slot `FontString` with automatic re-anchoring when switching corners.

## [1.0.1] - 2026-12-14

### Added
- Persistent `DaylightUIFP_DB` SavedVariables support.
- Slash commands (`/fpbags`, `/fpbadges`, `/fpbags on`, `/fpbags off`) to toggle badges on or off without reloading the UI.

## [1.0.0] - 2026-12-14

### Added
- Initial integration of Forever Profiteer's item valuation logic (`Analyzer.SaleAt`, `Prices.Sell`, `DETables`, `DEValue`, and `DENext`) with bag-slot action badges (`AH`, `DE`, `V`, `K`).
- Automatic badge refresh listeners for Forever Profiteer's `PRICES_UPDATED` and `SCAN_COMPLETE` events.
