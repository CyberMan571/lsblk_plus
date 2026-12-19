# Changelog

Release notes for `lsblk_plus`, structured per [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versioned with [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [v1.1.2] - 2026-12-19

### Added

* **Filter Reset Shortcut (`a`):** Clears any active TUI filter (`/` or `-F`) in a single keypress to show all devices again, with status bar feedback across all 5 locales.
* **Help Header Version Badge:** Displays the active release version (`[v1.1.2]`) in the top-right corner of the `-h` / `--help` header.

### Fixed

* **Comma-list Locale Install (`install.sh --lang en,tr`):** Supports comma-list language selection (`en,tr`, `all`) to install only chosen locale files (with `en` always present as base fallback), and stops non-`lsblk` argument errors from false reports of a missing `lsblk` dependency.

## [v1.1.1] - 2026-12-11

### Added

* **Header-aware Row Copy (`C` / `Shift+c`):** Copies the active row together with its column headers, stripping tree branch glyphs from `NAME`:
  * **Grid Mode:** Outputs a single self-contained box table (`┌─┬─┐`, `│ ... │`, `├─┼─┤`, `└─┴─┘`).
  * **Normal Mode:** Outputs a `COL1 | COL2` header line above the aligned row values.

### Fixed

* **Full-frame Grid Border:** Draws complete outer box borders (`┌─┬─┐`, `├─┼─┤`, `│ ... │`, `└─┴─┘`) around the Grid view in both TUI and static output.
* **Table-width Row Highlight:** Restricts the TUI selection bar strictly to the right edge of the table (`total_w`) instead of across the full terminal width.

## [v1.1.0] - 2026-12-11

### Added

* **Number-style Column Index (`-lc`, `--list-columns`):** Lists all 71 `lsblk -H` columns with index numbers, data types, and descriptions (with built-in fallback for older `util-linux` releases).
* **JSON Column Profile Builder (`-mc`, `--make-columns <name> <spec>`):**
  * Supports index numbers, ranges (`1-4/5/8`, `1-8`, `1-4 5 6-8`), and column names (`NAME/ALIGNMENT/ID-LINK`) with space, `/`, or `,` separators.
  * Writes profiles to `~/.config/lsblk_plus/<name>_NNN.json` with auto-increment sequence numbers.
* **Local Profile Browser & Validator (`-lp`, `--list-profiles`, `-up`, `--profile <name|file>`):**
  * Shows all JSON profiles in `~/.config/lsblk_plus/` with `[VALID]` / `[INVALID]` status.
  * Verifies JSON syntax (line/column pointer) and column names on every read and load, with typo hints (e.g., `ALIGNMEN3T` → `ALIGNMENT`).
* **Multi-Language Support (`-L`, `--lang` & `LSBLK_PLUS_LANG`):**
  * Moves all UI, help, error, summary, dependency check, and TUI strings into `locales/`.
  * Sets English (`en`) as default, with Turkish (`tr`), Japanese (`jp`), Simplified Chinese (`cn`), and Korean (`ko`) plus ISO aliases (`ja`, `zh`, `kr`).
* **TUI Clipboard & Keymap:**
  * `c` copies the active cell to the clipboard (`wl-copy`, `xclip`, `xsel`, `pbcopy`, or OSC 52 fallback) without tree branch glyphs on `NAME`.
  * `C` (`Shift+c`) copies the active row.
  * Assigns `r` to color toggle and `b` to compact empty-column toggle.
* **Multi-Distro Installer (`install.sh`) & Dependency Check (`--check-deps` / `--deps`):**
  * Provides `install`, `status`, and `uninstall` actions with `--user` (`~/.local/bin`) and `--system` (`/usr/local/bin`) targets.
  * Detects `apt`, `pacman`, `dnf`, `yum`, `zypper`, `apk`, `xbps`, and `emerge` to display distro-specific install hints for optional tools.
* **Native Help Reference:** Adds an explicit `lsblk --help` / `man lsblk` pointer in all 5 locales inside `-h` / `--help`.

### Changed

* **Native `-H` Pass-through:** Forwards `-H` directly to native `lsblk` instead of opening the custom column index (now on `-lc` / `--list-columns`).

### Fixed

* **Native `lsblk` Flag Error Output:** Prevents `(No such block device)` from appearing on unrelated `lsblk` CLI flag errors (such as unknown options).

## [v1.0.0] - 2026-12-03

### Added

* **Dynamic Alignment Engine:** Drops `tput lines` (`-w`) width limits and `column -S 10` pipes; columns fit full content width without line wraps.
* **Grid Mode (`-g`, `--grid`) & Disk Group Separators (`--gap <N>`):** Box-style table layout (`│`, `─┼─`, `-` empty cells) with configurable blank rows between top-level disk groups in both Normal and Grid views.
* **Interactive TUI Mode (`-p tui`, default on TTY):** Full-row highlight (`↑`/`↓`, `j`/`k`), dark active-column cursor with horizontal auto-scroll (`←`/`→`, `h`/`l`), live filter (`/`), and status footer.
* **Filters, Presets & Summary:**
  * `-C` / `--compact` to hide all-empty columns.
  * `-c` / `--color` for device-type and mount-status colors (`less -SRFX` safe).
  * `--preset <fs|hw|part|all>` for quick column sets.
  * `-F` / `--find <pattern>` to filter disk groups while keeping tree hierarchy.
  * `--summary` footer with total disks, capacity, and mount count.
* **Device Error & Empty-Pager Safeguards:** Clarifies missing/non-block device errors with `(No such block device)`, blocks `-o`/`-I` from swallowing `/dev/...` paths, and skips empty pager screens on errors.