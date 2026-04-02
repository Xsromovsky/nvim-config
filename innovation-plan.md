# Neovim innovation plan: fixes and Python developer additions

Analysis of `~/.config/nvim/` (NvChad v2.5) with fixes to apply and optional additions for Python, terminal, and general workflow.

---

## Part 1: Fixes (bugs and typos)

### 1.1 Pyright custom config never loaded (critical)

- **File:** `lua/configs/lspconfig.lua`
- **Issue:** `configs/pyright.lua` is never required. That file contains venv detection (`.venv/bin/python`, `venv/bin/python`), custom `root_dir`, and Pyright `pythonPath` — none of it runs. Pyright is only using NvChad defaults.
- **Fix:** In `lspconfig.lua`, after `require("nvchad.configs.lspconfig").defaults()` and `vim.lsp.enable(servers)`, add `require "configs.pyright"` so the custom Pyright setup is applied. (If NvChad v2.5 applies config by server name, alternatively merge the pyright options into a single lspconfig module that calls `vim.lsp.config("pyright", { ... })` or equivalent so venv and root_dir are used.)

### 1.2 Chadrc typos (statusline config ignored?)

- **File:** `lua/chadrc.lua`
- **Issue:** In `M.ui` you have `stausline` (missing 't') and `overriden_modules` (one 'r'). If NvChad's schema expects `statusline` and `overridden_modules`, this block may be ignored and your custom file path in the statusline might not apply.
- **Fix:** Rename to `statusline` and `overridden_modules` and confirm in NvChad docs/source that these are the correct keys.

### 1.3 Lazygit-config: formatting and call order

- **File:** `lua/configs/lazygit-config.lua`
- **Issue 1:** Line 31: `end  buf, win = nil, nil` — no newline between `end` and `buf`; harmless but messy.
- **Issue 2:** `project_root()` calls `fnisdirectory(root)` before `fnisdirectory` is defined (it's defined later in the file). In Lua this works because the whole file is parsed first, but the logic is clearer if the helper is defined above `project_root()` or in a local forward declaration.
- **Fix:** Add newline after `end`. Optionally reorder so `fnisdirectory` is defined (or declared) before `project_root()`.

### 1.4 Copilot keymaps without plugin

- **File:** `lua/mappings.lua` (lines 49–54)
- **Issue:** Mappings for Copilot Accept and `copilot_no_tab_map` are set, but the Copilot plugin is commented out in `plugins/init.lua`. If you're not using Copilot, these do nothing and can be removed or commented; if you use it, uncomment the plugin.
- **Fix:** Either remove/comment the copilot keymaps or enable the plugin in `plugins/init.lua`.

### 1.5 Format on save disabled

- **File:** `lua/configs/conform.lua`
- **Issue:** `format_on_save` is commented out, so Conform never runs on save (you only get formatting when you trigger it manually).
- **Fix:** If you want format-on-save for Python (e.g. Black), uncomment and configure `format_on_save` in the Conform opts.

---

## Part 2: Additions for Python developers

### 2.1 Run Python in terminal (high value)

- **Idea:** Run current file or selection in a terminal (split or toggle) using the project's Python (respecting venv).
- **Options:**
  - Small custom command + keymap: e.g. `:lua RunCurrentFile()` that runs `python %` or `python3 %` in a terminal (or in a dedicated terminal buffer), with cwd = file dir or project root.
  - Plugin: e.g. **code_runner.nvim** or **sniprun** (run snippet/file and show result).
- **Suggested:** One keymap (e.g. `<leader>r` or `<leader>pr`) to run current buffer; optional second keymap for running selected lines. Use `vim.fn.expand("%")` and detect venv (reuse logic from `configs/pyright.lua`) to pick the interpreter.

### 2.2 Pytest / test runner (high value)

- **Idea:** Run tests from Neovim (current file, current test, under cursor).
- **Options:**
  - **neotest** (with neotest-python + pytest): UI for test results, run tests from the editor, keymaps to run file/suite/test at cursor.
  - **vim-test** (or similar): simpler run-current-test via terminal.
- **Suggested:** Add neotest + neotest-python; keymaps like `<leader>tf` (file), `<leader>tn` (nearest), `<leader>ts` (suite). Ensures pytest is in the same venv (use project venv from pyright logic).

### 2.3 Python REPL / send to terminal (high value)

- **Idea:** Send line, selection, or block to a Python REPL (or terminal running `python`).
- **Options:**
  - **iron.nvim** or **toggleterm.nvim** with custom send: REPL in a split; send line/selection to it.
  - Custom: open a terminal buffer, start `python` (or venv python), then use `:lua SendToTerminal()` + keymaps to send current line or selection (e.g. `<leader>sl` for line, `<leader>ss` for selection — but you already use `<leader>sl` for session load; pick different prefix e.g. `<leader>xl` / `<leader>xs` for "execute line/selection").
- **Suggested:** Either iron.nvim (REPL-oriented) or a small helper that sends to a dedicated terminal buffer; keymaps under a distinct leader (e.g. `<leader>x`) to avoid clashing with session mappings.

### 2.4 Virtual env indicator / switcher (medium value)

- **Idea:** Show or switch active venv (for LSP, terminal, formatter, linter).
- **Current:** Pyright already gets venv from `configs/pyright.lua` (once loaded). Conform/nvim-lint may use $PATH; if the terminal or tools don't see the venv, they can be wrong.
- **Options:**
  - Statusline segment showing current venv (e.g. `(.venv)` or path) — compute from `find_python_path`-style logic or from `$VIRTUAL_ENV` if you set it in a terminal.
  - **venv-selector.nvim** or similar: pick venv per project and set it for LSP and/or terminal.
- **Suggested:** Add a small statusline component that shows venv when in a Python buffer (reuse workspace/root + `.venv`/`venv` detection). Optional: venv-selector.nvim for switching.

### 2.5 Linter / formatter: Ruff (medium value)

- **Current:** nvim-lint uses flake8; Conform uses Black. Both are fine; Ruff is a single fast tool that can replace both (lint + format).
- **Idea:** Use Ruff for linting and/or formatting (often faster, one config in `pyproject.toml`).
- **Options:** In nvim-lint, set `python = { "ruff" }` (and install ruff). In Conform, add `python = { "ruff_format" }` or keep Black. Optionally add Ruff to Mason so it's installable from Neovim.

### 2.6 Debugging (DAP) (medium value)

- **Idea:** Set breakpoints, step, inspect variables in Python.
- **Options:** **nvim-dap** + **nvim-dap-python** (or debugpy-based config). Mason can install debugpy; DAP config for Python with venv-aware interpreter.
- **Suggested:** Add nvim-dap and nvim-dap-python; keymaps for toggle breakpoint, continue, step over/into/out; optionally a small DAP UI (e.g. nvim-dap-ui). Use same venv detection as Pyright for the debug adapter.

### 2.7 Docstrings and snippets (lower priority)

- **Idea:** Generate docstrings (Google/NumPy/Sphinx style) and expand Python snippets.
- **Options:** **neogen** (docstring generation from LSP/treesitter); **LuaSnip** with Python snippet pack (NvChad may already ship LuaSnip); **vim-snippets** for classic snippets.
- **Suggested:** Add neogen for Python docstrings; ensure LuaSnip (or your snippet engine) has Python snippets you like.

### 2.8 Type hints and imports (lower priority)

- **Idea:** Add/remove type hints, organize imports.
- **Options:** Pyright already helps with types; **pyrightconfig.json** in project can tighten analysis. For imports: Conform with **isort** or Ruff (handles isort); or **organize-imports**-style plugin if available for Python.
- **Suggested:** Add isort (or Ruff's import sorting) to Conform for Python so format-on-save also sorts imports.

---

## Part 3: Terminal improvements

### 3.1 Toggle terminal and run in project root

- **Current:** NvChad provides terminal; lazygit-config runs in project root. General "open terminal in project root" may be missing.
- **Idea:** Keymap to toggle a terminal (or open one) with cwd = git root or current file's directory; reuse `project_root()`-style logic from lazygit-config or status-line.
- **Suggested:** One keymap (e.g. `<leader>tt` or use NvChad's default) that opens/toggles terminal with cwd set to project root when in a project.

### 3.2 Send-to-terminal keymaps

- **Idea:** Send current line or visual selection to the terminal (for any language; for Python this doubles as "send to REPL" if the terminal is running Python).
- **Options:** Plugin (e.g. **toggleterm.nvim** with send) or custom function that finds a terminal buffer and sends text. Keymaps e.g. `<leader>xl` (line), `<leader>xs` (selection).
- **Suggested:** Implement or add plugin so "run line/selection" uses the same terminal buffer when possible (and for Python, that buffer can be a REPL).

### 3.3 Terminal Esc to normal mode

- **Current:** In `mappings.lua`, terminal mapping for `<Esc>` to exit terminal mode is commented out.
- **Idea:** If you prefer Esc over `<C-\><C-n>`, uncomment and use `map('t', '<Esc>', '<C-\\><C-n>', opts)` (or leave as-is if you like the default).

---

## Part 4: Other improvements

### 4.1 Which-key / leader hints

- **Idea:** Show possible keys after `<leader>` (and optionally other prefixes) so you don't have to remember all mappings.
- **Options:** **which-key.nvim** (NvChad may include it; if not, add it and optionally style to match NvChad).
- **Suggested:** If not already present, add which-key so `<leader>s`, `<leader>g`, `<leader>p`, etc. show a popup with your session/git/Python keymaps.

### 4.2 Quick fix / diagnostic list

- **Current:** LSP and nvim-lint show diagnostics; you may or may not have a "list all diagnostics" / "quickfix" workflow.
- **Idea:** Keymap to open a list of diagnostics (or LSP code actions) for the buffer/project; optional "next/prev diagnostic" keymaps.
- **Options:** Built-in `vim.diagnostic.setqflist()` + `:copen`; or Telescope `diagnostics`; or NvChad's default if already set.
- **Suggested:** Ensure one keymap opens a diagnostic list (Telescope or quickfix); add if missing.

### 4.3 Session + branch reminder

- **Current:** persisted.nvim with `use_git_branch = true`; sessions are per branch.
- **Idea:** Optional statusline segment or message on load like "Session: &lt;branch&gt;" so you know which session you're in. Low priority.

---

## Summary diagram (conceptual)

```mermaid
flowchart TB
  subgraph fixes [Fixes]
    F1[lspconfig load pyright.lua]
    F2[chadrc statusline typos]
    F3[lazygit-config format and order]
    F4[copilot keymaps vs plugin]
    F5[conform format_on_save]
  end
  subgraph python [Python additions]
    P1[Run file / selection in terminal]
    P2[Pytest neotest]
    P3[REPL / send to terminal]
    P4[Venv indicator]
    P5[Ruff lint/format]
    P6[DAP debugging]
  end
  subgraph terminal [Terminal]
    T1[Toggle terminal in project root]
    T2[Send line/selection to terminal]
    T3[Terminal Esc mapping]
  end
  subgraph other [Other]
    O1[Which-key]
    O2[Diagnostic list]
  end
```

---

## Suggested order of implementation

1. **Fixes first:** Load `configs.pyright` from lspconfig (1.1); fix chadrc typos (1.2); optionally fix lazygit formatting (1.3); align Copilot keymaps with plugin (1.4); enable format_on_save if desired (1.5).
2. **High-value Python:** Run current file/selection in terminal (2.1); pytest via neotest (2.2); REPL or send-to-terminal (2.3).
3. **Medium:** Venv indicator (2.4); Ruff (2.5); DAP (2.6).
4. **Terminal and other:** Toggle terminal in project root (3.1); send to terminal (3.2); which-key and diagnostic list (4.1–4.2).

No file edits have been made; this is a plan only. Use when editing config in the future.
