# FP Bag Badges - DaylightUI Plugin

![FP Bag Badges - DaylightUI Plugin](Media/logo.png)
A lightweight World of Warcraft addon that displays **Forever Profiteer** item-action badges on bag slots through the Baganator corner-widget API used by DaylightUI.

## Features

- **Item-action badges**
  - **`AH` — Auction House:** Shows when the estimated net Auction House return is the best available sale option.
  - **`DE` — Disenchant:** Shows when the expected net disenchant value is higher than the vendor and Auction House alternatives, subject to the addon’s disenchant-knowledge check for bound items.
  - **`V` — Vendor:** Shows when the vendor sell price is the best available option.
  - **`V!` — Vendor Fallback:** Shows when **Vendor fallback** is enabled and an item's Auction House listing has low sell-through or deposit risk (`slowVendor` / negative `slowWorth`), distinguishing it from a normal vendor sale.
  - **`K` — Keep:** Shows for qualifying non-junk items when no sale or disenchant action is selected.
- **DaylightUI integration:** Registers a corner widget with `Baganator.API:RegisterCornerWidget` and adds a native settings page under **DaylightUI → Plugins → Forever Profiteer Badges**.
- **Appearance settings:**
  - Choose `Top Left`, `Top Right`, `Bottom Left`, or `Bottom Right`.
  - Set badge text size from `8px` to `18px`.
  - Customize the color and opacity of each badge category.
- **Persistent settings:** Stores settings in the `DaylightUIFP_DB` SavedVariables table and uses DaylightUI's module settings API when available.
- **Automatic refresh:** Requests bag-slot refreshes after Forever Profiteer emits `PRICES_UPDATED` or `SCAN_COMPLETE`. It uses Baganator's refresh API when available and falls back to DaylightUI's bag refresh API.
- **Slash commands:** Toggle badges without reloading the UI.

## Requirements

- **DaylightUI** (with **DaylightUI_Bags** module enabled)
- **Forever Profiteer**

The addon declares all three as required dependencies in its `.toc` file.

## Installation

1. Place the `FPBagBadges_DaylightUI` folder in your World of Warcraft `Interface/AddOns/` directory.
2. Confirm that the folder contains:
   - `FPBagBadges_DaylightUI.toc`
   - `Core.lua`
   - `Options.lua`
3. Restart the game or run `/reload`.
4. Ensure **FP Bag Badges (DaylightUI Plugin)** is enabled in the AddOns list, and that its required dependencies are enabled.

## Configuration

Open the DaylightUI options and go to **Plugins → Forever Profiteer Badges → Settings**.

- **Show bag badges:** Enable or disable badge overlays.
- **Vendor fallback:** Enabled by default. When on, items flagged with low Auction House sell-through or deposit risk fall back to Vendor with a distinct `V!` badge; when off, raw AH value is used.
- **Badge position:** Choose one of the four slot corners.
- **Badge text size:** Set a size from `8px` through `18px`.
- **Category Colors:** Click a swatch to change the color and opacity for Auction House (`AH`), Disenchant (`DE`), Vendor (`V`), Vendor Fallback (`V!`), or Keep (`K`).

Settings are saved between sessions.

## Slash Commands

- `/fpbags` or `/fpbadges` — Toggle badges on or off.
- `/fpbags on` — Enable badges.
- `/fpbags off` — Disable badges.

The addon prints the resulting ON/OFF state in chat and refreshes the bags.

## Package Details

- **Addon folder:** `FPBagBadges_DaylightUI`
- **SavedVariables:** `DaylightUIFP_DB`
- **Current package version:** `1.2.2` (see `FPBagBadges_DaylightUI.toc`)

## License

Community / Open Source — feel free to modify and adapt for your WoW Forever UI setup.
