# Changelog

## [1.0.3] (2026-12-17)
### Added
- **Zero-Config Dual-Spec Talent Backup (`charProfile.specBindings`):**
  - Automatically maintains a non-destructive per-spec binding snapshot (`Spec 1` and `Spec 2`) even when you have not created or linked any presets on Page 5. Whenever Blizzard's C++ engine purges unlearned talent spells (such as *Penance* or *Power Infusion*) while you visit your off-spec, switching back automatically offers a 1-click **Restore Talent Bindings** Hero-Card (or auto-loads into `/bcc` in *Auto-Open* mode).
- **macOS `Cmd (Meta)` Quick-Bind Tooltip Hint:**
  - Spellbook 1-Click Direct Bind tooltips now automatically include `Cmd` (`Shift/Ctrl/Alt/Cmd + Click`) on macOS clients or whenever `Meta` rows/bindings are active.

### Fixed
- **Taint-Free Minimap & Quick-Tools Opening + Full `MinimapButtonButton` Compatibility (`UIParent` Secure Hover Proxy):**
  - `BetterClickCastingMinimapButton` and the Sidebar Quick-Tools **Open Click Cast** button remain 100% unprotected standard `Button` frames (`IsProtected() == false` so `MinimapButtonButton`, `HidingBar`, and `MBB` group the minimap button cleanly), while a decoupled `UIParent`-anchored `SecureActionButtonTemplate` hover proxy intercepts out-of-combat left-clicks to run Blizzard's localized `SLASH_CLICKCASTING1` completely `[SECURE]`.
  - Eliminates `MultiActionBar_ShowAllGrids` taint on `MainActionBar:SetPointBase()`, `StanceBar:ClearAllPointsBase()`, `MultiBarRightButtonContainer*:SetShown()`, and `ActionBarButtonUpdateFrame.frames` (`Blizzard_GamepadActionBars/ActionBarButton.lua:965` `<secret boolean>`).
  - Silenced `BCCBLOCK|...` diagnostic lines in normal chat (still recorded in `lastDebugReport` for `/bcc debug copy`, and printed live only when `/bcc debug live` is enabled).
- **1-Preset Healer Dual-Spec Recovery (`activeName == linkedPreset.name`):**
  - Fixed an issue where linking a healing preset only to `Spec 1` (with no preset linked to `Spec 2` DPS) skipped the Dual-Spec Hero-Card upon switching back to `Spec 1` because `activePreset` still matched `Spec 1`'s preset name even after Blizzard purged talent spells like *Penance*. `OnActiveSpecGroupChanged` now verifies live `C_ClickBindings` entries against the linked preset.
- **Hover Overlay Live Preview Width on Page 4:**
  - Replaced the legacy `390 px` width cap on the Page 4 Hover Overlay Live Preview card with dynamic stage-aware sizing and right-edge text clipping so longer localized `[OUT OF RANGE]` tags (such as Spanish `[FUERA DE ALCANCE]`) never overlap mana costs.

## [1.0.2] (2026-12-09)
### Added
- **Smart Target Context Filter for Unit Hover Overlay (`unitHoverFilterByTarget`, enabled by default):**
  - Automatically hides ally-only healing/helpful spells when hovering hostile unit frames and enemy-only offensive spells when hovering friendly unit frames, while keeping dual-purpose spells (such as *Holy Shock* or *Penance*), macros, and interactions visible on both.
  - Toggle anytime on Page 4 (**Hover Overlay -> Filter Spells by Target (Friend / Enemy)**) or via `/bcc hover filter`.

### Fixed
- **Taint-Free Async Spell Loading (`SpellEventListener` Isolation):** Replaced `Spell:CreateFromSpellID():ContinueOnSpellLoad()` in `Modules/ClickBindingUI.lua` with an isolated private `SPELL_DATA_LOAD_RESULT` event listener frame so `_G.SpellEventListener.callbacks` remains 100% untainted (`[SECURE]`). Fixes `[Blizzard_GamepadActionBars/ActionBarButton.lua:965] attempt to perform boolean test on a secret boolean value (execution tainted by 'BetterClickCasting')` when interacting with world quest objects or class aura flyouts.

## [1.0.1] (2026-12-08)
### Fixed
- **Minimap Button Collector Compatibility (`MinimapButtonButton`, `HidingBar`, `MBB`):** Reverted `BetterClickCastingMinimapButton` from `SecureActionButtonTemplate` back to a standard unprotected `Button` so third-party minimap button collectors can group and manage it cleanly again instead of leaving it detached on the minimap rim.

## [1.0.0] (2026-12-08)
### Added
- **Redesigned 6-Page Sidebar Command Center (`BetterClickCastingSettingsFrame`, `880 x 696 px`):**
  - Replaced the old 4-tab layout with a modern 6-section Sidebar Command Center (**Click Cast & Ranks**, **Spellbook**, **Matrix & Order**, **Hover Overlay**, **Presets & Dual-Spec**, and **Profiles & System**), complete with pinned sidebar Quick Tools (`Open Click Cast`, `Free Keys Matrix`, `Unlock Overlays`), thematic Blizzard UI icons (including a custom 3x3 Mini-Matrix grid icon), and a 2-column control grid with an auto-hiding scrollbar (`0 px` scrolling required on all 6 standard pages).
  - **Global Live Search Across All 6 Sections:** Search settings by English or localized title, description, or keywords from the top-right search bar with instant inline toggle/cycle buttons and 1-click **Jump** buttons.
  - **3 Authentic Sticky Live Previews (Pinned Outside Scroll):**
    - **Page 1 (Click Cast & Ranks):** Live replica of `ClickBindingLineTemplate` reacting in real time to Grouping Headers, Compact Rows, Rank Tags, Downrank Highlighting, Inline Rank Switcher, Smart Rules, Live Mana, and the Hover Eye icon (with a Downrank / Max toggle).
    - **Page 2 (Spellbook):** Live replica of `SpellBookItemTemplate` slots showing 1-Click Direct Bind glow, top-edge `BCCBindBadge`, and *Show All Spell Ranks*.
    - **Page 4 (Hover Overlay):** Live replica of the Unit Frame Hover Overlay inside a **100% transparent 3D-world glass cutout** so you can evaluate **Opacity (`30%` to `100%`)**, **Scale**, **Mana**, **Rank Tags**, and **`[OOR]`** directly against the live game world, plus an interactive visual **6-Point Unit Frame Anchor Diagram**.
  - **Embedded Drag & Drop Reorder Editor & Inline Preset / Dual-Spec List:** Reordering mouse buttons (`MB1..MB31`) and matrix modifiers now lives directly on Page 3 (**Matrix & Order**), and character presets with one-click **`[Spec 1]` / `[Spec 2]`** toggles live inline on Page 5 (**Presets & Dual-Spec**).
- **Live DEV Alert System (`/bcc debug live`):**
  - Added an opt-in runtime anomaly watcher (`debugLiveAlerts`, disabled by default; toggle via `/bcc debug live`, `/bcc debug live test`, or Page 6 under System) that opens a session-deduplicated copy-paste diagnostic report (`BCCALERT|...`, paused during combat and Gamepad Standby) whenever an unexpected `ADDON_ACTION_BLOCKED` / `ADDON_ACTION_FORBIDDEN`, Spellbook tab rescue, `SPELLS_CHANGED` purge rescue, post-Save profile count mismatch, or layout overflow occurs.
- **Modular 5-Module Architecture & CI Pipeline:**
  - Refactored `ClickBindingUI.lua` into 5 focused modules (`ClickBindingUI.lua`, `HeroCardUI.lua`, `FreeKeysMatrixUI.lua`, `PresetsAndImportUI.lua`, `DiagnosticsUI.lua`) plus reusable `SettingsWidgets.lua`, backed by automated GitHub CI validation (Lua 5.1 syntax, TOC integrity, and 100% `enUS`/`deDE`/`esES` locale parity).

### Fixed
- **Taint-Free Minimap Left-Click (`SecureActionButtonTemplate`):** Converted `BetterClickCastingMinimapButton` to `SecureActionButtonTemplate` running `/stopmacro [combat]\n/clickcast` on left-click so opening Click Casting from the Minimap executes Blizzard's native secure path without tainting `MultiBar*.showAllButtons` or `MainActionBar.snappedFrames`.
- **Spellbook Tab Forced on Cold `/reload` & Open Talent Tree (`N`):** `EnsureSpellBookTabForClickBinding()` now pre-loads `PlayerSpellsFrame_LoadUI()` when unloaded and handles `GetTab() == nil` right after `/reload`, while a targeted `OnShow` rescue switches `PlayerSpellsFrame` to the minimized Spellbook tab if `/clickcast` was invoked while the Talent Tree was already open.
- **SaveButton & Combat Shield Hardening:** Decoupled `saveButtonGlowFrame` onto `UIParent` (zero custom fields written onto Blizzard's `SaveButton`), fixed a race condition in `saveCombatShield` `OnUpdate` via `combatLockActive`, and added an `InCombatLockdown()` guard to `/bcc debug taintlog`.
- **Source Character Preselection on Page 6:** `GetSelectedSourceCharProfile()` now strictly excludes the currently active character (preferring alts of the same class with saved bindings) and cleanly disables the Copy buttons when no other character profile exists yet.

## [0.9.3] (2026-11-23)
### Fixed
- **Active Preset Persistence on Save (`HideUIPanel` Before `SaveButton` Post-Hook):** Fixed a race where Blizzard's native `SaveButton:OnClick` called `HideUIPanel(ClickBindingFrame)` (`OnHide`) before our post-hook ran, causing newly loaded presets to roll back to the previously active preset even when clicking **Save**. Loaded presets are now held strictly as a preview until **Save** is clicked and reliably committed right after `OnHide` (verified by a new regression test in `/bcc debug deep`).
- **False Dual Spec Popup on Login / `/reload`:** Removed `forceTrigger` on `ACTIVE_TALENT_GROUP_CHANGED` and added a `1.5s` boot grace window after `PLAYER_ENTERING_WORLD` so initial login, `/reload`, and zone transitions never trigger a false Dual Spec Hero-Card popup when your active spec has not actually changed.

## [0.9.2] (2026-11-23)
### Added
- **Dual Spec Switch Hero-Card Popup (`ShowSpecPresetHeroCard`):**
  - Switching between Primary (`Spec 1`) and Secondary (`Spec 2`) with a linked preset now automatically pops up the movable Hero-Card in the default *Hero-Card* mode, displaying your new spec's dominant talent-tree icon (via *WoW Forever*'s `C_Traits` API), the linked preset name and binding count, and a 1-click **`Load '<Preset>'`** button that opens `/bcc`, loads the preset, and highlights Blizzard's **Save** button.
  - Added `/bcc test spec [1|2]` so you can preview and click through the Dual Spec Hero-Card anytime (using your linked preset or an in-memory demo preset without modifying SavedVariables).
- **Combat Shield on Blizzard's `Save` Button (`SetProfileByInfo` Protection):**
  - Added a taint-free `UIParent`-parented combat overlay over `ClickBindingFrame.SaveButton` while `InCombatLockdown()` is active (`Combat active: Click Save after combat!`), preventing accidental combat clicks from triggering `[ADDON_ACTION_BLOCKED] SetProfileByInfo()`.

### Fixed
- **Reliable Dual Spec Switch Detection (`PLAYER_TALENT_UPDATE` & `SPELLS_CHANGED` Diff Tracking):** Tracks `lastActiveSpecGroup` across `PLAYER_LOGIN`, `PLAYER_ENTERING_WORLD`, `ACTIVE_TALENT_GROUP_CHANGED`, `PLAYER_TALENT_UPDATE`, and `SPELLS_CHANGED` (with a `0.4s` debounce) so switching Primary and Secondary specs in *WoW Forever*'s Talents tab always triggers the linked preset popup or auto-load reliably.
- **Live `[Spec 1]` / `[Spec 2]` Tags in Open Preset Dropdown:** Linking or unlinking a preset to `Spec 1` or `Spec 2` now updates all `[Spec 1]` / `[Spec 2]` tags live inside the open Preset dropdown via `MenuResponse.Refresh` (`AddInitializer`) and immediately refreshes Tab 4 without needing to close and reopen the menu.
- **Extended ActionBar Diagnostics in `/bcc debug deep`:** Expanded `MultiBar` checks to include `MultiBar5`, `MultiBar6`, and `MultiBar7`, and cleanly classifies the known Blizzard `MultiBar*.showAllButtons` side-effect (triggered whenever `/bcc` opens a closed `PlayerSpellsFrame`) as a transparent `[WARN]` note rather than a false `[ERR]` failure.

## [0.9.1] (2026-11-22)
### Added
- **Dual Spec Preset Linking (`Spec 1` / `Spec 2`, `/bcc preset spec1|spec2`):**
  - You can now optionally link any saved character preset to your **Primary Spec (`Spec 1`)** or **Secondary Spec (`Spec 2`)** directly in the **`Preset: ...`** context menu (or via `/bcc preset spec1 <Name>` and `/bcc preset spec2 <Name>`).
  - When you switch specs via Dual Spec (`ACTIVE_TALENT_GROUP_CHANGED`), Better Click Casting automatically notifies you of the linked preset for your new spec (or automatically loads it into `ClickBindingFrame` ready to Save when `/bcc` is open or Trainer Upgrade Behavior is set to *Auto-Open & Prepare*).
- **Dedicated `Add Binding` Section Header for the Empty Slot:** When grouping is active inside `ClickBindingFrame`, the green **`Empty`** slot for adding new bindings is now visually separated under its own **`Add Binding`** section header instead of appearing inside the last modifier group.
- **Test-Runner Console for `/bcc debug deep`:** Upgraded the self-test output window to a color-coded `[ OK ]` / `[WARN]` / `[ERR ]` diagnostic console with a **`Compact Report (Ctrl+C)`** switch and a 4-part Dual Spec simulator.

### Fixed
- **Reorder Editor Button Labels (`GROUP_BUTTON_NUMBER_FORMAT` Bug):** Fixed raw localization key names (`GROUP_BUTTON_LEFT`, `GROUP_BUTTON_NUMBER_FORMAT`) showing up in the Reorder Mouse Buttons list and the MMO button dropdown (`MB6..MB31`) by using Blizzard's native localized button names across all client languages.
- **Live Re-Sorting in `ClickBindingFrame` While Reordering:** Reordering mouse buttons or modifiers in `/bcc order` now triggers an immediate live re-sort inside the open `ClickBindingFrame` without needing to close and reopen it.
- **Seamless 2-Layer Spellbook Taint Shield (`ON_BAR_HIGHLIGHT_MARKS` / ActionBar Protection):** Keeps `BCCSecureCastButton` (`FrameLevel + 4`) pre-configured and shown underneath `BCCQuickBindButton` (`FrameLevel + 5`) on tainted Spellbook slots so closing `/bcc` during combat leaves zero gap where `SpellBookItemMixin:OnIconEnter()` could taint `_G.ON_BAR_HIGHLIGHT_MARKS` and cause `SetCooldown` / `SetAttribute` / `SetShown` errors on ActionBars.
- **Empty Realm Name (`"Name ()"`) Profile Key Migration:** Added a guard against empty `GetRealmName()` during early `ADDON_LOADED` and automatic migration of any `"Name ()"` character profile entries to the full realm key.
- **Dual Spec Talent Spells Disappearing After Spec Switch (e.g. *Penance*, *Power Infusion*):**
  - **Preset Loading (`keepUnlearnedSpells`):** Loading a character preset (`/bcc preset load` or via the Preset dropdown) now preserves talent spells from your other spec even while they are currently unlearned (displaying them as `[NOT LEARNED]` until you switch back to that spec), instead of skipping and removing them from the binding list. (Cross-character imports via `/bcc copy` or `!BCC1:...!` strings continue to filter out foreign class spells).
  - **Protection Against Blizzard's `SPELLS_CHANGED` Purge While `/bcc` Is Open:** Blizzard's native `ClickBindingFrameMixin:OnEvent("SPELLS_CHANGED")` deletes all currently unlearned spells from `ClickBindingFrame.dataProvider` whenever `SPELLS_CHANGED` fires while the Click Cast window is open. Better Click Casting now snapshots active custom bindings in the open window and immediately restores any talent bindings purged by `SPELLS_CHANGED` so saving changes in your off-spec never wipes your main-spec talent bindings.
  - **`ACTIVE_TALENT_GROUP_CHANGED` & `PLAYER_TALENT_UPDATE` Cache Sync:** Added immediate and delayed Spellbook cache refreshes after Dual Spec switches so newly re-activated multi-rank talent spells (like *Penance*) are recognized immediately.

## [0.9.0] (2026-11-22)
### Added
- **Drag & Drop Mouse Button & Matrix Modifier Reordering (`/bcc order`, incl. MMO Mice `MB6..MB31`):**
  - Added a dedicated Drag & Drop editor (**`Reorder Buttons & Matrix`**, accessible via Tab 1, Tab 3, the **`Reorder`** button inside the Free Keys Matrix, or **`/bcc order`**) with two side-by-side reorderable lists:
    - **Left List (`Mouse Buttons`)**: Reorder `LMB`, `RMB`, `MMB`, `MB4`, `MB5`, and any MMO mouse buttons (`MB6` through `MB31`) via live mouse Drag & Drop or `^` / `v` buttons. The custom mouse button order applies simultaneously to **Free Keys Matrix columns**, the **Unit Frame Hover Overlay**, and **`ClickBindingFrame` / `/bcc list` sorting**. Each mouse button also includes a column visibility checkbox for the Free Keys Matrix, plus a **`+ Add MMO Mouse Button (MB6..MB31)`** menu and a 1-click **`Preset: LMB | MMB | RMB`** button (`/bcc order middle`).
    - **Right List (`Modifiers`)**: Reorder all modifier rows in the Free Keys Matrix via live Drag & Drop or `^` / `v` buttons.
- **Per-Row Hover Overlay Visibility Eye Toggle (`BCCEyeButton`):**
  - Added a free-standing **Eye icon** directly above the delete (`X`) button on every bound row in `ClickBindingFrame` (with live mana costs aligned flush to the left of the eye icon).
  - **Left-Click** the eye icon on any spell, macro, or interaction row to show (`100%` opacity, cyan) or hide (`28%` opacity, dimmed) that specific binding in the Unit Frame Hover Overlay.
  - Default interaction bindings (**Target Unit** and **Open Context Menu**) now start hidden by default in the Hover Overlay (replacing the old global Tab 3 checkbox) and can be individually enabled via their eye icon.
- **Configurable `Default-Visible` Matrix Rows & `Edit Mode` (`/bcc keys combos`):**
  - Renamed the Matrix combinations toggle to **`Edit Mode (Show all combinations)`** and expanded macOS `Meta` support to all 15 modifier combinations (`S + C + M`, `S + A + M`, `C + A + M`).
  - While `Edit Mode` is active, a **`Default`** checkbox column appears at the end of every row so you can choose which modifier rows (`Direct`, `Shift`, `Ctrl`, `Alt`, `Meta`, or multi-modifier combos) are displayed when `Edit Mode` is unchecked.
- **Adaptive 1-Line / 2-Line `44 px` Spellbook Keybind Badges:**
  - Redesigned Spellbook keybind badges (`BCCBindBadge`) to span the exact `44 px` width of Spellbook icons flush along the top border: single-line (`44x15`) for direct clicks without modifiers (`LMB`, `MMB`) and two-line (`44x23`) with the modifier in gold on top (`SHIFT`, `C+S`) and the mouse button in green below (`MMB`, `RMB`) so long combinations never truncate or cover the spell artwork.

### Fixed
- **Direct Spellbook Casting Outside `/bcc` (`ADDON_ACTION_FORBIDDEN: CastSpellBookItem()`):**
  - Separated Spellbook slot overlays into two distinct frames: `BCCQuickBindButton` is now strictly active only while `ClickBindingFrame` (`/bcc`) is open, while slots tainted by a prior `/bcc` session or automatic tab switch are covered outside `/bcc` by `BCCSecureCastButton` (`SecureActionButtonTemplate` with native `SecureActionButton_OnClick`, `useOnKeyDown = false`, `checkselfcast = true`, and `PostClick` support for `Shift`-chat links and drag pickup). Clicking spells in the Spellbook outside `/bcc` now casts them 100% taint-free while keeping `_G.PET_ACTION_HIGHLIGHT_MARKS` and `PetActionBar` completely protected.

## [0.8.3] (2026-11-21)
### Added
- **macOS `Meta` (`Command`) Support in Free Keys Matrix (`5x5` / `12x5`, `/bcc keys meta`) & Hover Overlay:**
  - Automatically expands the Free Keys Matrix on macOS (`IsMacClient()`) or whenever any active binding uses `META` from `4x5` (20 slots) to **`5x5` (25 slots: `Direct`, `Shift`, `Ctrl`, `Alt`, `Meta`)**, and in combinations mode from `8x5` (40 slots) to **`12x5` (60 slots, adding `Shift + Meta`, `Ctrl + Meta`, and `Alt + Meta` with compact row height)**.
  - Added `/bcc keys meta [auto|on|off]` so players on any platform can toggle or preview the `Meta` rows at any time.
  - Extended `UnitHoverTooltip` (`IsAnyModifierDown`) with `IsMetaKeyDown()` so the Unit Frame Hover Overlay triggers when holding the `Command (META)` key on macOS in *"Modifier Only"* mode.

### Fixed
- **macOS `ALT + META` / `SHIFT + META` / `CTRL + META` Modifier Collision:** Fixed `Constants.GetModifierSortInfo` ignoring `"META"`, which previously caused two-modifier combinations with `META` (such as `ALT + META`) to receive the same sort index as single modifiers (`ALT`) and overwrite the single-modifier cell in the Free Keys Matrix. All 16 `SHIFT / CTRL / ALT / META` combinations now have distinct, collision-free sort orders (`1..16`, verified by `/bcc debug deep`).
- **Single-Line Modifier Labels in Free Keys Matrix:** Widened the left modifier label column in the Free Keys Matrix (`84 px`) so multi-modifier labels (`Shift + Meta`, `Shift + Ctrl`, `Mayús + Ctrl`, `Mayús + Meta`) always render on a single line without wrapping, and disambiguated Spanish `Mayús+C+A` from `Meta`.

## [0.8.2] (2026-11-15)
### Added
- **Full Gamepad (Beta) Standby Mode & Failsafe Info Badge (`SetPreferredGamepadInteractTarget` Protection):**
  - Automatically enters a 100% passive Standby mode whenever Blizzard's Gamepad / Controller UI mode (`InputUtil.IsGamepadUIEnabled()`) is active, while all saved Click Cast bindings in `C_ClickBindings` remain natively active in combat.
  - Physically detaches all custom Mouse & Keyboard child buttons (`:SetParent(nil)`) from `ClickBindingFrame` and `PlayerSpellsFrame` and pauses all UI hooks, overlays, and context menus so Blizzard's `SmartNavigation` (`Utility.FindButtons`) and `FrameControlsManager` (`SetPreferredGamepadInteractTarget`) stay 100% untainted.
  - Displays a failsafe red **`BCC: Gamepad Standby`** info badge below the Mouseover Cast checkbox in `ClickBindingFrame` with a high-strata tooltip (`TOOLTIP` strata above Blizzard's Gamepad selection arrow) explaining why Mouse & Keyboard UI features pause during Gamepad (Beta) mode.
  - Switches live between Gamepad Standby and full Mouse & Keyboard mode via `INPUT_DEVICE_INTERFACE_TRANSITION` without requiring `/reload`.
- **Automated Deep Stress & Taint Self-Test (`/bcc debug deep`):**
  - Added a 5-stage diagnostic stress test to `/bcc debug deep` that verifies `enUS` / `deDE` / `esES` locale key & format-string parity (`321` keys), `!BCC1:...!` export/import roundtrip fidelity across all `27` settings and bindings, `SpellRanks` cache integrity, full UI lifecycle chaining (`ClickBindingFrame` grouping & compact modes, all 4 `SettingsUI` tabs, `4x5`/`8x5` Free Keys Matrix, and overlay unlock/lock), and extended `issecurevariable` taint checks.

## [0.8.1] (2026-11-15)
### Fixed
- **Target-of-Target (`targettarget`) Secret Boolean Guard in Hover Overlay:** Fixed a Lua error (`attempt to perform boolean test on a secret boolean value`) when hovering over `TargetFrameToT` (`targettarget`) or other compound unit frames where `UnitIsUnit` (`SecretWhenUnitComparisonRestricted`) or `UnitInRaid` (`SecretWhenUnitIdentityRestricted`) returns a restricted `<secret boolean>` value.
- **Blizzard Options (`SettingsPanel`) ScrollBox Taint Prevention:** Switched the `Esc -> Options -> AddOns -> Better Click Casting` category from `Settings.RegisterVerticalLayoutCategory` (with `CreateSettingsButtonInitializer` + `AddSearchTags`) to an isolated `Settings.RegisterCanvasLayoutCategory` panel so Blizzard's shared `SettingsList.ScrollBox` and global Options search remain 100% untainted when scrolling over protected Blizzard settings rows.
- **Closing Settings & Matrix Windows via `'X'` in Combat:** Replaced the default `UIPanelCloseButton` `OnClick` handler (`HideUIPanel(parent)`, which is blocked on `UIParent` during `InCombatLockdown()`) with a direct `frame:Hide()` handler across all custom AddOn windows (`BetterClickCastingSettingsFrame`, the Free Keys Matrix, and all popups) so they can be closed with `'X'` at any time during combat.

## [0.8.0] (2026-11-13)
### Added
- **Per-Character Binding Presets / Loadouts (`/bcc preset`):**
  - Save and switch between multiple named Click Cast setups on the same character (such as **Raid**, **Dungeon**, or **Solo / Off-Spec**).
  - Switch presets directly via the **`Preset: ...`** selector in the top-left header of `ClickBindingFrame`, manage them in Tab 4 (`Profiles & Share`), or use `/bcc preset [load|save|del|list] <Name>`.
- **Visual Free Keys Matrix (`4x5` / `8x5` Cheat-Sheet, `/bcc keys`):**
  - Added a movable visual grid showing all bound and **`[FREE]`** mouse button combinations across `LMB`, `RMB`, `MMB`, `MB4`, and `MB5` (`Direct`, `Shift`, `Ctrl`, `Alt`), with live spell icons, rank tags, and full spell tooltips.
  - **Expandable `8x5` Combo Grid (`/bcc keys combos`):** Toggle **`Show modifier combinations (8x5)`** inside the matrix window to expand the grid from 20 slots (`4x5`) to 40 slots (`8x5`, adding `Shift+Ctrl`, `Shift+Alt`, `Ctrl+Alt`, and `S+C+A`).
  - **Quick Access & Auto-Open (`/bcc keys auto`):** Open the matrix via the **`Matrix`** header button inside `ClickBindingFrame`, Right-Clicking the settings gear icon, `/bcc keys`, or enable **`Auto-open with /bcc`** inside the matrix window so it opens automatically alongside `ClickBindingFrame`.
- **Compact Binding Rows (`/bcc compact`, Default: On):**
  - Reduces row height in `ClickBindingFrame` from `46 px` to `32 px` so almost twice as many bound spells fit on screen without scrolling (toggleable in Tab 1 or via `/bcc compact`).
- **Unlearned Spell Detection After Talent Respec (`[NOT LEARNED]`):**
  - Automatically detects bound spells that are currently not learned in your Spellbook (for example after a talent respec) and flags them with a desaturated icon, red **`[NOT LEARNED]`** tag, and tooltip warning in `ClickBindingFrame`, the Free Keys Matrix, and the Unit Frame Hover Overlay.
- **Live Out-of-Range Indicator in Unit Frame Hover Overlay (`[OOR]`, `/bcc range`):**
  - Checks live spell range against the hovered unit (`C_Spell.IsSpellInRange`) and marks out-of-range spells with a dimmed row and red **`[OOR]`** tag (toggleable in Tab 3 or via `/bcc range`).

### Fixed
- **Gamepad Mode Protection (`SetPreferredGamepadInteractTarget`):** Added `InputUtil.IsGamepadUIEnabled()` guards before automatic Spellbook tab switches so `Blizzard_GamepadSharedUtility/FrameControlsManager` never taints `shownFrames` when Gamepad mode is active, and added Gamepad taint checks to `/bcc debug`.
- **Overlay Unlock (`/bcc move`) & Hover Anchor Persistence:** Integrated the Free Keys Matrix into `/bcc move` (unlocking all 3 movable frames at once) and prevented dragging the Hover Overlay during `/bcc move` from overwriting `Anchor: Cursor` with `Free Position`.
- **Companion Window Z-Order & Auto-Close:** Set `BetterClickCastingSettingsFrame` and the Free Keys Matrix to `MEDIUM` strata with `SetToplevel(true)` so clicking any open window brings it naturally to the front, and both companion windows automatically close when `ClickBindingFrame` closes.

## [0.7.3] (2026-11-11)
### Fixed
- **Hover Overlay vs. Player Buff & Debuff Icons (`BuffFrame` / `DebuffFrame`):** Fixed the Unit Frame Hover Overlay appearing when hovering over the player's own Buff, Debuff, or Totem icons (where Blizzard attaches `self.unit = PlayerFrame.unit` to each `AuraButtonTemplate` button). `IsGenuineUnitFrame` now requires a genuine `SecureUnitButton` (`SecureButton_GetUnit`, `ClickCastFrames`, or named HUD UnitFrame) and explicitly excludes `BuffFrame`, `DebuffFrame`, `ExternalDefensivesFrame`, `DeadlyDebuffFrame`, and `TotemFrame`.

## [0.7.2] (2026-11-11)
### Fixed
- **Hover Overlay vs. Character Panel Stat Rows (`PaperDollFrame`):** Fixed the Unit Frame Hover Overlay appearing when hovering over Movement Speed or Weapon Damage stat rows in the Character / Pet / Inspect panel (where Blizzard sets `statFrame.unit = "player"` on the text row). `FindHoveredUnitFrame` now strictly verifies that a hovered frame is an actual clickable Unit Button (`SecureButton_GetUnit`, `ClickCastFrames`, or HUD UnitFrame) and ignores Character, Inspect, and Spellbook panels.
- **Full-Width Save Button Glow:** Replaced the square tutorial slot atlas on `ClickBindingFrame.SaveButton` with Blizzard's 3-slice `newplayertutorial-yellowGlow-redbutton-left/middle/right` button glow pattern so the golden highlight spans the full width of the Save button cleanly at any resolution.

## [0.7.1] (2026-11-11)
### Fixed
- **Hover Overlay Position Reset (`UnitHoverTooltip.ResetPosition`):** Fixed a Lua function declaration order issue when resetting the unlocked Unit Frame Hover Overlay position via Right-Click or `/bcc resetpos`.

## [0.7.0] (2026-11-11)
### Added
- **Character Profiles, Direct Copy & `!BCC1:...!` String Import/Export (Tab 4: `Profiles & Share`):**
  - **Direct Character Copy (`/bcc copy`):** Automatically snapshots your Settings, Click Cast Keybinds, and Smart Rules per character (including full *WoW Forever* first and last names). Copy **Settings + Keybinds**, **Keybinds Only**, or **Settings Only** from any character on your account with 1 click.
  - **Intelligent Cross-Character Spell Rank & Macro Resolution:** Imported or copied spell bindings automatically resolve to the highest compatible learned rank or Smart Rule (`MAX`, `MAX-1`, `MAX-2`, `MAX-3`, `FIXED`) on the target character and match macros by name, preparing all bindings directly in `ClickBindingFrame` with the native **Save** button highlighted.
  - **Compact `!BCC1:...!` Export & Import Strings (`/bcc export`, `/bcc import`):** Share or back up **Settings + Keybinds** (`all`), **Keybinds Only** (`bindings`), or **Settings Only** (`settings`) via safe, URL-escaped strings without `loadstring`.
  - **Character-Specific Settings (`/bcc charsettings`) & Merge Mode (`/bcc merge`):** Optionally isolate settings for individual characters instead of account-wide, and choose whether importing/copying keybinds replaces or merges with your current bindings.
- **Full Spanish Localization (`esES` / `esMX`) & Live Language Switcher (`/bcc lang`):**
  - Added complete Spanish (`esES` and `esMX`) localization alongside English (`enUS` / `enGB`) and German (`deDE`), always backed by a 100% English fallback.
  - Added a live **AddOn Language** selector in Tab 2 (`Auto (Client)`, `English`, `Deutsch`, `Español`) and `/bcc lang [auto|en|de|es]` that switches all UI text on the fly without `/reload`.

### Fixed
- **Hover Overlay vs. Right-Click Context Menus:** Lowered the Unit Frame Hover Overlay from the `TOOLTIP` layer to the `DIALOG` layer (above all unit frames, but strictly below Blizzard's `FULLSCREEN_DIALOG` context menus, dropdowns, and `GameTooltip`) and added automatic hiding while any right-click context menu (`Menu.GetManager():IsAnyMenuOpen()`) is open.
- **Unified English Output for `/bcc debug`:** Standardized all live taint diagnostic messages and copyable reports in `/bcc debug` to English for easier international bug reporting.

## [0.6.0] (2026-11-10)
### Added
- **Dedicated 3-Tab Settings Window (`BetterClickCastingSettingsFrame` & `/bcc cfg`):**
  - Replaced the right-click context menu with a movable, Blizzard-styled settings window organized into three clean tabs: **Click Cast**, **Spellbook & General**, and **Hover Overlay**.
  - Accessible via the gear button inside `ClickBindingFrame`, Right-Clicking the Minimap button, `Esc -> Options -> AddOns -> Better Click Casting` (fully indexed in Blizzard's global Options search bar), or `/bcc cfg`.
- **Hover Overlay Fine-Tuning & Global Unlock Mode (`/bcc move`):**
  - Added sliders for **Overlay Scale** (`70%` to `150%`) and **Background Opacity** (`30%` to `100%`), plus toggles for **Show Mana Costs** and **Show Rank Status Tags** (`[MAX]`, `[-1]`, `[-2]`).
  - **Global Overlay Unlock & Placeholder Mode (`/bcc move` / `/bcc unlock`):** Simultaneously unlocks both the Rank Update Hero-Card and the Unit Frame Hover Overlay with green borders and sample rows so you can position both cards anytime (Right-Click either card to reset to default position).
- **Click Cast & Spellbook Quality-of-Life Enhancements:**
  - **Live Mana Costs in Binding Rows (`/bcc mana`):** Displays each bound spell rank's mana or resource cost right-aligned in the top row of the Click Cast list.
  - **Move Default Interactions to Bottom (`/bcc bottom`):** Places the default `Target Unit` and `Open Context Menu` rows at the bottom of the list so custom spell bindings start right at the top.
  - **Configurable Trainer Upgrade Behavior (`/bcc trainer [card|auto|off]`):** Choose whether learning new spell ranks at a class trainer shows the **Upgrade Hero-Card** (`card`), **Auto-Opens & Prepares** `/bcc` with the Save button highlighted (`auto`), or stays **Manual Only** (`off`).
  - **Auto-Select Active Class/Spec Spellbook Tab (`/bcc autotab`):** Automatically switches the Spellbook from the General tab (`Tab 1`) to your primary class tab (`Tab 2`) when opening Click Cast Bindings.
  - **Copyable Binding Summary (`/bcc list`):** Generates a clean, formatted text summary of all bound spells, ranks, mana costs, and Smart Rules for easy copying (`Ctrl+C`), sharing, or backup.
- **Complete Power-User `/bcc` Slash Command Set:**
  - Every setting and action can now be controlled directly via `/bcc` commands (`/bcc help`, `/bcc cfg`, `/bcc upgrade`, `/bcc list`, `/bcc move`, `/bcc resetpos`, `/bcc group`, `/bcc hover`, `/bcc anchor`, `/bcc trainer`, `/bcc mana`, `/bcc bottom`, `/bcc autotab`, `/bcc combat`, `/bcc status`).

### Fixed
- **Spellbook Portrait Button Tooltip:** Fixed Blizzard's Spellbook portrait button inside `ClickBindingFrame` showing *"Talents"* (`PLAYERSPELLS_BUTTON`) instead of *"Spellbook"* (`SPELLBOOK`).
- **Spellbook Cooldown Secret-Value Protection:** Unregistered `SPELL_UPDATE_COOLDOWN` on tainted `SpellBookItemFrame` instances so `SetCooldown()` never receives restricted `<secret number>` cooldown values during combat or active GCD.

## [0.5.0] (2026-11-09)
### Added
- **Unit Frame Hover Overlay (Optional, Default: Off):**
  - Displays a compact, 100% taint-free overlay when hovering over unit frames (`Only While Holding Modifier` or `Always When Hovering Unit Frames`).
  - Shows the currently active modifier (`No Modifier`, `SHIFT`, `CTRL`, `ALT`, etc.) and a clean 3-column table of bound spells for that modifier: mouse button (`LMB`, `RMB`, `MMB`, `MB4+`), spell icon + name + rank with `[MAX]` / `[-1]` / `[-2]` status tags, and live mana costs.
  - **Live Out-of-Mana Detection:** Automatically grays out spell rows and highlights mana costs in red when your current mana is insufficient for that rank.
  - **6 Anchor Options:** Follow Mouse Cursor, attach to the hovered Unit Frame (`Top`, `Bottom`, `Left`, `Right`), or use a `Free Position (Saved & Movable)` that can be dragged anytime while `/bcc` is open or via the menu unlock toggle.
  - **Combat & Interaction Toggles:** Hidden in combat by default with an optional `Show in Combat` setting, plus an optional toggle to include `Target Unit` and `Open Context Menu` actions.

## [0.4.3] (2026-11-06)
### Fixed
- **Complete Spellbook Hover Taint Protection (`_G.PET_ACTION_HIGHLIGHT_MARKS` & `PetActionBar:SetShownBase()`):**
  - Extended `BCCQuickBindButton` so it shields all valid `SpellBookItem` slots (including passive spells, unlearned spells, and when 1-Click Direct Bind is disabled) while `ClickBindingFrame` is open, as well as any `SpellBookItem` slots whose `elementData` was initialized while opening `ClickBindingFrame` via `/bcc` or the Minimap button.
  - Outside of Click Binding mode, clicks on shielded `SpellBookItem` slots cleanly forward to `OnModifiedIconClick` and `OnIconClick` while keeping `_G.PET_ACTION_HIGHLIGHT_MARKS` and `_G.ON_BAR_HIGHLIGHT_MARKS` 100% untainted during combat target changes (`TargetNearestEnemy`).
  - Moved the automatic *"Show All Spell Ranks"* CVar sync (`ShowAllSpellRanks = 1`) to login/addon load instead of calling `UpdateDisplayedSpells(true, false)` during `ClickBindingFrame:OnShow`.
- **Enhanced `/bcc debug` Diagnostics:**
  - Added a copyable `Ctrl+C` dialog popup (`/bcc debug` on findings or `/bcc debug copy`), `SpellBookFrame` element taint inspection, and status reporting for overlay-shielded Spellbook items.

## [0.4.2] (2026-11-06)
### Fixed
- **Rank 1 -> Rank 2 Smart Rule Initialization:** Bound spells that currently only have `Rank 1` learned in the Spellbook are now automatically initialized with the **Always MAX** rule in the background. When learning `Rank 2` at a class trainer later, the Upgrade Hero-Card reliably appears so you can upgrade immediately or switch to **Fixed Rank** via *"Keep Current Ranks"*.

## [0.4.1] (2026-11-06)
### Fixed
- **Combat `PetActionBar:SetShownBase()` Taint Fix:** Decoupled the Spellbook 1-Click Quick-Bind overlay (`BCCQuickBindButton`) hover and drag handlers from `SpellBookItemMixin:OnIconEnter`, `OnIconLeave`, and `OnIconDragStart` so hovering spells in the Spellbook while Click Cast Bindings is open never calls `PetActionBar:ClearPetActionHighlightMarks()` or `PetActionBar:Update()` from AddOn context.
- **Diagnostics (`/bcc debug`):** Added an in-game taint scanner command (`/bcc debug` and `/bcc debug taintlog`) that inspects `PetActionBar`, action bars, `EditModeManagerFrame`, and highlight globals via `issecurevariable`.

## [0.4.0] (2026-11-06)
### Added
- **Smart Rank Rules (Per Binding):**
  - Assign automatic rank rules per binding in the inline rank dropdown: **Always MAX**, **Always MAX - 1**, **Always MAX - 2**, **Always MAX - 3**, or **Fixed Rank (No Auto-Update)**.
  - Existing max-rank bindings automatically start with **Always MAX**, while intentional downranks start as **Fixed Rank**.
- **Rank Update Hero-Card:**
  - When learning new spell ranks at your class trainer (or on login/reload with pending Smart Rule updates), a movable Blizzard-styled notification card displays all affected bindings and their rank transitions.
  - **Open & Upgrade:** Opens Click Cast Bindings, applies the new ranks from your Smart Rules, and highlights the **Save** button in gold.
  - **Keep Current Ranks:** Locks the listed bindings to their current fixed rank (**Fixed Rule**) so the reminder won't appear again for them.
  - Remembers its screen position when dragged.

## [0.3.1] (2026-11-06)
### Fixed
- **Spellbook vs. Talent Tree Tab Fix:** Opening Click Cast Bindings after viewing the Talent Tree (`N`) now automatically switches `PlayerSpellsFrame` back to the **SpellBook** tab instead of opening the Talent Tree in the center of the screen and closing `ClickBindingFrame`.

## [0.3.0] (2026-11-05)
### Added
- **List Grouping & Logical Sorting:**
  - Switchable grouping inside `ClickBindingFrame` via the header selector pill (`Group: Modifier`) or the Settings menu: group by **Modifier** (`Direct Click`, `Shift + Click`, `Ctrl + Click`, `Alt + Click`), **Mouse Button** (`LMB`, `RMB`, `MMB`, `MB4+`), **Action Type** (`Spells`, `Pet Actions`, `Macros`), or **Off** (flat list with logical mouse-button and modifier sorting).
- **1-Click Direct Bind in Spellbook:**
  - Added a `"1-Click Direct Bind"` pill checkbox at the bottom-left of `SpellBookFrame` while `ClickBindingFrame` is open, allowing any mouse button (including `LMB`, `RMB`, `MMB`, `MB4+`, and `Shift/Ctrl/Alt` modifiers) to bind spells in a single click.
- **Persistent Spellbook Key Badges:**
  - Bound key badges (`LMB`, `RMB`, `MMB`, `S-LMB`, `MB4`, `MB5`) and tooltip lines now remain visible in the Spellbook at all times (even when `ClickBindingFrame` is closed) using `C_ClickBindings.GetProfileInfo()`.
- **Modernized Integrated Buttons:**
  - Upgraded the inline rank switcher (`92x22`), the permanently visible row delete button, the `"Group: ..."` header selector, the Spellbook `"1-Click Direct Bind"` bar, and Spellbook key badges with Blizzard's dark/gold rounded pill atlases (`common-dropdown-c-button`, `common-dropdown-a-button`).
  - Added a native gear badge (`questlog-icon-setting`) to the circular settings portrait button inside `ClickBindingFrame`.
- **Minimap Button & Addon Compartment:**
  - Uses Blizzard's native `clickcast-icon-mouse` atlas for crisp, mipmapped in-game rendering.
  - Left-Click to directly open/close Blizzard's native Click Cast Bindings window (`ClickBindingFrame`).
  - Right-Click to open the Better Click Casting Settings menu.
  - Freely draggable around the Minimap (`BetterClickCastingDB.minimapAngle`) plus `/bcc` and `/bcc minimap` slash commands.
- **Native Settings Button inside `ClickBindingFrame`:**
  - Added a circular settings portrait button right next to the Macro and Spellbook buttons at the top right of `ClickBindingFrame`.
  - Live toggles for: Rank in Name, `[MAX]` & Downrank Highlighting, Inline Rank Switcher, Full Tooltips, 1-Click Spellbook Quick-Binding, Spellbook Key Badges, Auto-Enable *"Show All Spell Ranks"* while Click Binding is open, and Minimap Button visibility.
  - **1-Click Action:** *"Upgrade All Bound Spells to MAX Rank"* directly from the settings menu.

## [0.2.0] (2026-11-05)
### Added
- **Inline Rank Switcher:** Switch between all learned ranks of a bound spell directly inside the Click Cast Bindings list via Left-Click dropdown (with mana costs and tooltips), Right-Click (instant upgrade to MAX rank), or Mouse Wheel scrolling without re-binding the mouse button.
- **Max-Rank & Downrank Detection:** Clearly distinguishes between your highest learned rank (`[MAX]`) and lower ranks (`Rank X / Max Y`).
- **Full Row Tooltips:** Hovering any spell, pet action, or macro in `ClickBindingFrame` displays the full rank-accurate spell tooltip or macro body.
- **Spellbook Quick-Binding:** Clicking a spell in the Spellbook while in Click Binding mode always adds/fills a slot automatically without having to click *"Add Binding"* first.
- **Spellbook Key Badges:** Displays the bound mouse button shorthand (`M1`, `S-M2`, etc.) directly on bound spell ranks in the Spellbook.
- **Localization & Modular Architecture:** Full `enUS` (default fallback) and `deDE` localization with modular `Core/`, `Locales/`, and `Modules/` structure.

## [0.1.0] (2026-11-05)
### Added
- Initial release displaying spell ranks (`C_Spell.GetSpellSubtext`) in `ClickBindingFrame` rows, icon rank badges (`R1`, `R2`, ...), and unbound warning messages.
