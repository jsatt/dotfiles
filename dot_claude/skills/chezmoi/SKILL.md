---
name: chezmoi
description: Conventions for working with the user's chezmoi-managed dotfiles. Use whenever the work touches ~/.local/share/chezmoi, a chezmoi source path (dot_*, private_*, *.tmpl), or the user asks to add, edit, or apply a dotfile or config. Not for unrelated repos.
---

# Chezmoi

Source of truth is `~/.local/share/chezmoi`. Never edit the applied file in `$HOME` when a source file exists.

## Finding the source file

- Applied → source: `chezmoi source-path ~/.config/foo`
- Is it managed: `chezmoi managed | grep foo`
- Naming: `dot_` → `.`, `private_` → mode 0600, `executable_` → +x, `.tmpl` → Go template, `symlink_` → symlink.

## Editing

- Edit the source file, not the target.
- For `.tmpl` files, keep template logic minimal. Shared snippets go in `.chezmoitemplates`.
- OS or host differences: use `.chezmoi.os` / `.chezmoi.hostname` in templates, or `.chezmoiignore` for whole files.
- Never put secrets in the repo. Use the configured secret mechanism or `private_` files that are not committed with real values.

## Verifying (read-only, always safe)

- `chezmoi diff` — what apply would change
- `chezmoi status` — summary of drift
- `chezmoi execute-template < file.tmpl` — render a template
- `chezmoi doctor` — environment problems

## Applying

- Always run `chezmoi diff` first and show it to the user.
- `chezmoi apply` only with explicit approval. Prefer scoping to a path: `chezmoi apply ~/.config/foo`.
- If the target was edited directly (drift), run `chezmoi diff`, then ask whether to `chezmoi add` it back into source or overwrite it.

## Adding new files

- `chezmoi add <path>` for plain files, `chezmoi add --template <path>` if it needs templating.
- Confirm with the user before adding anything under `~/.ssh`, `~/.aws`, or other credential locations.

## Git

- The source dir is a git repo. Commit only when asked. Follow the existing short, lowercase message style (e.g. `update codecompanion configs`).
