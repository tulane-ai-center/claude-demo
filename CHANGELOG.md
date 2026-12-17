# Changelog

## Unreleased

### Added
- GitHub Codespaces environment with Claude Code and Python, so bootcamp participants can work in a browser without installing software. Each participant supplies their own TulaneAI key as a personal Codespaces secret.
- All Claude Code model settings point to Haiku 5.5, because each TulaneAI key covers one model.
- `local-setup/` guide for running Claude Code on a Mac, Windows, or Linux computer through the NebulaOne gateway, with the key kept in the system's encrypted storage.
- `tulaneai-keys.md`, steps for creating an API key at tulaneai.tulane.edu. Both setup guides link to it.
- `mcp/` guide for connecting Claude Code to the PubMed and World Bank MCP servers, with an example for each. Requests to these servers do not pass through the TulaneAI gateway.
- Setup scripts for Mac and Linux (`local-setup/setup.sh`) and Windows (`local-setup/setup.ps1`). One command checks and stores the key, installs Claude Code and Python, and downloads the tutorial.
- MCP guide section on where to find other servers and what to check before installing one.
- README section explaining what `CLAUDE.md` is and how to write one for a research project.
- README section on changing the API key or model that `claude-tulane` uses on a local computer.
- README section on connecting the Claude desktop app to TulaneAI through its third-party inference settings. The gateway accepts only the `x-api-key` scheme there, and the model must be entered by hand.

### Changed
- The README now presents three ways to run Claude, in this order: the desktop app, the command line, and Codespaces. Codespaces came first before, but it was more setup than most participants needed. Its details moved to `codespaces.md`, and the steps for changing a key or model moved to `local-setup/README.md`.
- The README explains how the desktop app's chat and Code windows differ in their access to local files.
- The README explains how to switch the desktop app between TulaneAI and a personal Claude account by signing out and back in.
- The MCP guide now has participants ask Claude to install the PubMed and World Bank servers. The typed commands remain as a backup.
- The local command is now `claude-tulane` instead of `claude-nebula`. It is a standalone program rather than a shell function, and plain `claude` is left unchanged.
- `claude-tulane` also works in Codespaces, where it runs the already configured `claude`. The guides now use one command everywhere. Existing codespaces need a rebuild to get it.
- `claude-tulane` now starts Claude Code in `manual` permission mode, so it asks before acting. Claude Code's own default is auto mode, which approves lower-risk actions itself.

### Fixed
- `claude-tulane` approves the TulaneAI key in `~/.claude.json` before starting. Claude Code's first-run prompt defaults to "No", which disconnected TulaneAI and was not asked again.
