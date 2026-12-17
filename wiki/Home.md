# Better Click Casting Wiki

Welcome to the official documentation for **Better Click Casting** for *WoW Forever*.

**Better Click Casting** upgrades Blizzard's built-in **Click Cast Bindings** (`ClickBindingFrame`) and **Spellbook** (`PlayerSpellsFrame`) with full **Spell Rank support**, **Smart Rank Rules**, **Per-Character Binding Presets**, a **Visual Free Keys Matrix**, **1-Click Spellbook Binding**, a **Unit Frame Hover Overlay**, and **Character Profile Sharing**, all while staying 100% native and taint-free.

---

## 1. Quick Start

### How to Open Better Click Casting
* **Click Cast Bindings Window**:
  * Type **`/bcc`** in chat.
  * **Left-Click** the **Better Click Casting** Minimap button (or the Addon Compartment entry).
  * Or open via `Esc -> Options -> Keybindings -> Click Casting`.
* **Better Click Casting Settings Command Center (6 Sections)**:
  * Type **`/bcc cfg`** in chat (or `/bcc cfg 1` through `/bcc cfg 6`).
  * **Right-Click** the **Better Click Casting** Minimap button.
  * Click the **Gear Icon** in the top-left portrait area of Blizzard's Click Cast Bindings window.
  * Or open via `Esc -> Options -> AddOns -> Better Click Casting`.
  * Includes a **Global Live Search Bar** across all 6 sections, **3 Sticky Live Previews** (with a 100% transparent 3D-world glass cutout on Page 4 for evaluating Hover Overlay opacity), and a clean zero-scroll layout.

---

## 2. Spellbook Direct-Binding & Key Badges

When you open `/bcc`, **Better Click Casting** automatically opens your Spellbook alongside the Click Cast window, switches to your primary class tab, and activates **Show All Spell Ranks**.

* **1-Click Direct Bind**: Simply press your desired mouse button (or modifier + mouse button, such as `Shift + Left-Click` or `Mouse Button 4`) directly on any spell icon in your Spellbook to bind that exact spell rank immediately.
  * **Important Note (`LMB` / Left-Click)**: Be careful when clicking a spell with an unmodified **Left-Click (`LMB`)** while the Click Cast window is open, as this will immediately bind that spell to `LMB` and override your default **Target Unit** left-click action! (You can re-add *Target Unit* anytime via **Add Binding**, or toggle 1-Click Direct Bind in Tab 2 / via `/bcc qb`).
* **Adaptive 1-/2-Line `44 px` Spellbook Key Badges**: Bound spells display a `44 px` badge flush along the top edge of their Spellbook icon (1-line for unmodified clicks like `LMB` or `MMB`, and 2-line with the modifier in gold on top and the mouse button in green below, such as `SHIFT` / `RMB` or `C+S` / `MMB`) so you can see every bound rank without covering the spell icon.

---

## 3. Spell Ranks, Smart Rank Rules & Trainer Upgrades

In *WoW Forever*, spells have multiple ranks with different healing/damage values and mana costs.

### Visual Rank Indicators, Compact Rows & Inline Rank Switcher
* **Rank & Live Mana Display**: Every spell row in `ClickBindingFrame` shows its exact bound rank and current mana cost.
* **Compact Binding Rows (`/bcc compact`, Default: On)**: Reduces row height in `ClickBindingFrame` from `46 px` to `32 px` so almost twice as many bound spells fit on screen without scrolling.
* **Unlearned Spell Warning (`[NOT LEARNED]`)**: If a bound spell is currently not in your Spellbook (for example after a talent respec), its icon is desaturated and the row is highlighted in red with a **`[NOT LEARNED]`** tag so you immediately spot inactive bindings.
* **Max-Rank vs. Downrank Highlighting**:
  * Spells at your highest learned rank display a green **`[MAX]`** tag.
  * Intentional or outdated downranks are highlighted in orange with a hint showing your highest available rank, such as **`(Rank 2 / Max 4)`**.
* **Inline Rank Switcher Dropdown**:
  * **Left-Click** the compact rank button on any row to switch between all learned ranks of that spell (showing mana costs and full tooltips) without re-binding your mouse button.
  * **Right-Click** the rank button to jump straight to your highest learned rank (**`MAX`**).
* **Free Keys Matrix (`Edit Mode`, `Default` Rows & Drag-&-Drop Reordering, `/bcc keys` & `/bcc order`)**:
  * Click the **`Matrix`** header button inside `ClickBindingFrame` (or **Right-Click** the settings gear icon, or type **`/bcc keys`**) to open a live visual matrix of all bound and **`[FREE]`** mouse button combinations (`Direct`, `Shift`, `Ctrl`, `Alt`, plus `Meta` on macOS across `LMB`, `RMB`, `MMB`, `MB4`, `MB5`, and optional MMO mouse buttons `MB6..MB31`).
  * Enable **`Edit Mode (Show all combinations)`** (`/bcc keys combos`) to expand all modifier combinations (up to 15 rows) and use the **`Default`** checkboxes at the end of each row to choose which rows appear in your compact default matrix.
  * Click **`Reorder`** inside the matrix (or type **`/bcc order`**) to open the Drag & Drop editor where you can reorder mouse buttons (affecting both the Matrix and the Unit Frame Hover Overlay, including a 1-click **`Preset: LMB | MMB | RMB`** button and **`+ Add MMO Mouse Button (MB6..MB31)`**) as well as Matrix modifier rows.

### Smart Rank Rules
You can assign a **Smart Rank Rule** to each spell binding via the Inline Rank Switcher dropdown:
* **Always MAX**: Automatically tracks your highest learned rank when you visit a class trainer.
* **Always MAX - 1 / MAX - 2 / MAX - 3**: Automatically keeps the binding 1, 2, or 3 ranks below your highest learned rank for mana-efficient downranking!
* **Fixed Rank**: Locks the binding to a specific rank and never prompts for upgrades.

### Trainer Upgrade Behavior (Tab 1)
When you learn a new spell rank that affects one of your bindings, you can choose between three behaviors:
1. **Show Upgrade Hero-Card (Default)**: Displays a movable floating notification card after learning a new rank (once out of combat). Clicking **Update** opens the Click Cast window, applies your Smart Rules, and highlights Blizzard's **Save** button.
2. **Auto-Open & Prepare**: Automatically opens the Click Cast window as soon as you close the trainer window (and are out of combat), pre-applies all rank upgrades, and highlights Blizzard's **Save** button.
3. **Manual Only**: Disables automatic notifications; you can still upgrade anytime inside `/bcc` or via `/bcc max`.

> **Why do I need to click Blizzard's "Save" button myself?**
> In the modern WoW client, Blizzard protects `C_ClickBindings.SetProfileByInfo` with `SecretArguments = "AllowedWhenUntainted"`. To keep your UI 100% free of combat taint and protected action errors, **Better Click Casting** prepares all rank changes in the list and highlights Blizzard's native **Save** button with a golden glow so your single hardware click saves the profile cleanly through Blizzard's secure code.

---

## 4. Unit Frame Hover Overlay (Page 4)

The optional **Unit Frame Hover Overlay** shows a compact, live HUD card whenever you hover over a clickable Unit Frame (`PlayerFrame`, `TargetFrame`, `FocusFrame`, `PartyFrame`, `CompactRaidFrame`, or third-party unit frames registered in `ClickCastFrames`).

* **Activation Modes**:
  * **Off**: Disabled.
  * **When Holding a Modifier (`Shift` / `Ctrl` / `Alt`)**: Only appears while you hold a modifier key over a unit frame.
  * **Always on Unit Frame Hover**: Appears whenever your cursor rests on a unit frame and dynamically updates as you press `Shift`, `Ctrl`, or `Alt`.
* **Per-Row Eye Visibility Toggle (`BCCEyeButton`)**: Every bound row in `ClickBindingFrame` has an **Eye icon** directly above the delete (`X`) button. Click the eye icon to show (`100%` opacity, cyan) or hide (`28%` opacity, dimmed) that specific binding in the Unit Frame Hover Overlay. Default interactions (**Target Unit** and **Open Context Menu**) start dimmed/hidden by default and can be individually enabled via their eye icon.
* **Live Mana, Out-of-Mana, Out-of-Range (`[OOR]`) & Smart Target Context Filter**: Displays live mana costs for each bound spell (dimming the row and turning mana red when out of mana), checks live spell range against the hovered unit (`C_Spell.IsSpellInRange`, marking out-of-range spells in red with **`[OOR]`**, `/bcc range`), and automatically filters ally-only healing spells on hostile targets and enemy-only offensive spells on friendly targets while keeping dual spells (like *Holy Shock* or *Penance*), macros, and interactions visible (`/bcc hover filter`).
* **6 Anchor Modes**: Attach the overlay to the **Cursor**, **Top Edge**, **Bottom Edge**, **Left Edge**, **Right Edge** of the hovered unit frame, or place it at a **Free Movable Position** on your screen.
* **Global Unlock & Placeholder Mode (`/bcc move`)**: Unlocks all movable Better Click Casting windows (**Upgrade Hero-Card**, **Unit Frame Hover Overlay**, and **Free Keys Matrix**) with a green border so you can drag them anywhere on screen. **Right-Click** any unlocked card to reset its position.

---

## 5. Per-Character Presets, Direct Copy & `!BCC1:...!` Share Strings (Pages 5 & 6)

**Better Click Casting** automatically snapshots your Settings, Click Cast Keybinds, and Smart Rules per character (including full *WoW Forever* first and last names).

* **Per-Character Binding Presets & Dual Spec Support (`/bcc preset`, Page 5)**:
  * Save multiple named Click Cast setups on the same character (for example **Discipline**, **Shadow**, **Raid**, or **Dungeon**) and switch between them anytime via the **`Preset: ...`** button in the top-left header of `ClickBindingFrame`, in the inline Preset Manager on **Page 5 (`Presets & Dual-Spec`)**, or via **`/bcc preset [load|save|del|list|spec1|spec2] <Name>`**.
  * **Dual Spec Talent Protection, Spec Linking & Automatic Talent Backup**: Presets preserve talent-specific spells (such as *Penance* or *Power Infusion*) even if loaded while in your off-spec, and protect open `ClickBindingFrame` lists against Blizzard's `SPELLS_CHANGED` purge. Link any preset to **Primary Spec (`Spec 1`)** or **Secondary Spec (`Spec 2`)** with 1-click toggles on Page 5 or in the Preset menu: switching specs automatically pops up a 1-click **Dual Spec Hero-Card** whenever your active bindings differ from the linked preset (even if only one spec uses a preset). Even **without** creating any presets, Better Click Casting automatically keeps a per-spec talent snapshot and offers a 1-click **Restore Talent Bindings** card when returning to a spec whose talent spells were cleared by WoW during off-spec play.
* **Direct Character Copy (`/bcc copy`, Page 6)**:
  * Select any other character on your account in **Page 6 (`Profiles & System`)** and choose **Settings + Keybinds**, **Keybinds Only**, or **Settings Only**.
  * **Cross-Character Spell Rank Resolution**: When copying bindings to a lower-level alt or twink, **Better Click Casting** automatically matches spells by name and applies your Smart Rule (`MAX`, `MAX-1`, `MAX-2`, `MAX-3`, `FIXED`) using the highest compatible rank learned by the target character! Macros are matched automatically by name.
* **Compact `!BCC1:...!` Export & Import Strings (`/bcc export`, `/bcc import`)**:
  * Share your setup with friends or back it up as a safe, compact `!BCC1:...!` text string (no `loadstring` or executable code).
* **Merge vs. Replace & Character-Specific Settings**:
  * Enable **Merge Keybinds** (`/bcc merge`) to add imported bindings without deleting your existing non-conflicting bindings.
  * Enable **Character-Specific Settings** (`/bcc charsettings`) if you want a specific character to use its own independent AddOn settings instead of the global account profile.

---

## 6. Complete `/bcc` Slash Command Reference

Every setting and action can be controlled both in the graphical Settings window (`/bcc cfg`) and via `/bcc` slash commands:

| Command | Description |
| :--- | :--- |
| `/bcc` | Toggle Blizzard's Click Cast Bindings window + Spellbook |
| `/bcc cfg [1\|2\|3\|4\|5\|6]` | Open the Better Click Casting Settings Command Center (optionally directly on Page 1 to 6) |
| `/bcc profile` | Open Page 6 (`Profiles & System`) |
| `/bcc preset [load\|save\|del\|list\|spec1\|spec2] <Name>` | Load, save, delete, list, or link named Click Cast presets to Dual Spec (`Spec 1` / `Spec 2`) |
| `/bcc export [all\|bindings\|settings]` | Open the `!BCC1:...!` export popup |
| `/bcc import [all\|bindings\|settings]` | Open the `!BCC1:...!` import popup |
| `/bcc copy [all\|bindings\|settings] <Name>` | Copy Settings and/or Keybinds from a saved character (supports first + last name) |
| `/bcc charsettings` | Toggle character-specific settings for the current character |
| `/bcc merge` | Toggle Merge vs. Replace mode when importing/copying keybinds |
| `/bcc max` | Prepare all bound spells in `ClickBindingFrame` at their highest learned rank |
| `/bcc keys [combos\|auto\|meta]` | Toggle the visual Free Keys Matrix (`combos` toggles Edit Mode with all combinations & Default checkboxes, `auto` toggles auto-open with `/bcc`, `meta` toggles macOS Meta rows) |
| `/bcc order [middle\|reset]` | Open the Drag & Drop Reorder editor for mouse buttons (`MB1..MB31`) & Matrix modifier rows (`middle` sets `LMB \| MMB \| RMB`, `reset` restores defaults) |
| `/bcc list` | Open a copyable text summary of all current Click Cast bindings and free slots |
| `/bcc move` (or `/bcc unlock`) | Toggle the Global Overlay Unlock & Placeholder mode |
| `/bcc reset` | Reset all movable overlay and window positions to default |
| `/bcc group [mod\|button\|type\|none]` | Set Click Cast list grouping mode |
| `/bcc trainer [card\|auto\|off]` | Set Trainer Upgrade behavior |
| `/bcc hover [off\|mod\|always\|filter]` | Set Unit Frame Hover Overlay activation mode or toggle the Friend/Enemy target context filter |
| `/bcc anchor [cursor\|top\|bottom\|left\|right\|free]` | Set Unit Frame Hover Overlay anchor mode |
| `/bcc scale <70-150>` | Set Unit Frame Hover Overlay scale (`70%` to `150%`) |
| `/bcc alpha <30-100>` | Set Unit Frame Hover Overlay background opacity (`30%` to `100%`) |
| `/bcc lang [auto\|en\|de\|es]` | Switch AddOn language live in-game without `/reload` |
| `/bcc qb` / `/bcc badges` / `/bcc allranks` / `/bcc autotab` | Toggle Spellbook Quick-Bind, Badges, Auto-Show All Ranks, or Auto Class-Tab |
| `/bcc ranks` / `/bcc downrank` / `/bcc switcher` / `/bcc mana` | Toggle Rank in Name, Downrank Highlight, Inline Rank Switcher, or Mana Costs |
| `/bcc compact` / `/bcc range` | Toggle Compact Binding Rows (`32 px`) or Hover Overlay Out-of-Range (`[OOR]`) indicator |
| `/bcc rules` / `/bcc bottom` / `/bcc tooltips` / `/bcc minimap` | Toggle Smart Rank Rules, Move Interactions to Bottom, Tooltips, or Minimap Button |
| `/bcc status` | Print current active settings in chat |
| `/bcc test [spec [1\|2]]` | Prepare 2 spells for the Smart Rule Hero-Card test, or preview the Dual Spec Hero-Card live for Spec 1 or 2 |
| `/bcc debug [deep\|live\|taintlog\|copy]` | Run live `issecurevariable` taint diagnostics (`deep` runs the 5-stage stress & roundtrip self-test, `live` toggles automatic copy-paste DEV alerts, `live test` previews the alert popup) |
| `/bcc help` | List all available slash commands in chat |

---

## 7. Frequently Asked Questions (FAQ)

**Q: Does Better Click Casting cause action bar or pet bar taint in combat?**
**A:** No. Better Click Casting uses non-destructive `hooksecurefunc` hooks, shields spellbook slots with a 2-layer overlay (`BCCSecureCastButton` + `BCCQuickBindButton`), suppresses restricted cooldown secret-values on tainted spellbook items, shields Blizzard's **Save** button during combat against `SetProfileByInfo` errors, reads unit frames passively without attaching scripts to protected frames, and leaves final profile saving to a hardware click on Blizzard's native `SaveButton`. Tip: If you configure any MultiBar to *InCombat* / *OutOfCombat* visibility in Blizzard's Edit Mode, open Click Casting via Blizzard's native `/clickcast` (or open your Spellbook via `P` first) so Blizzard's `MultiActionBar_ShowAllGrids` runs completely untainted. You can verify your UI status anytime in-game with `/bcc debug deep`.

**Q: Does the Unit Frame Hover Overlay work with third-party unit frames (like ElvUI, Cell, Grid2, ShadowedUnitFrames)?**
**A:** Yes! Any unit frame that uses Blizzard's `SecureUnitButtonTemplate` (`unit` attribute) or registers in the standard global `ClickCastFrames` table is detected automatically.

**Q: Which languages are supported?**
**A:** English (`enUS` / `enGB`), German (`deDE`), and Spanish (`esES` / `esMX`), with a 100% English fallback and a live in-game switcher (`/bcc lang`).
