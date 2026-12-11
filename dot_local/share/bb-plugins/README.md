# Custom bb plugins

Chezmoi manages the plugin source and the Workspace Layout skill. On macOS or
Linux, start bb with Node and npm available, then run `chezmoi apply`. Setup
builds and registers the plugins from this directory. You can also run
`python3 ~/.local/share/bb-plugins/setup.py` after applying these files.

Codex Low Titles uses the Codex CLI and its existing login on the primary
machine. Run `bb settings ai-services test thread-title` to check it.

In the chezmoi source repo, add future standalone plugins under
`dot_local/share/bb-plugins/` with a `package-lock.json`, and future bb skills
under `dot_bb/skills/`. Build output and dependencies stay on each machine.
