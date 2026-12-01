# Ripgrep (`~/.config/ripgrep`)

Global `rg` defaults referenced by `RIPGREP_CONFIG_PATH` in `zsh/.zshenv`:
- `--smart-case`, `--hidden`, `--follow`, `--line-number`
- Excludes `.git/`, `node_modules/`, `vendor/`, `storage/`, `dist/`, `.next/`, `__pycache__/`, `.venv/`, `.pytest_cache/`, `.ruff_cache/`, and lockfiles (`*.lock`, `package-lock.json`).
