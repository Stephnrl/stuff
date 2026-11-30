## Destination
Nexus: a terminal-native orchestrator for AI coding harnesses (Claude Code,
Codex, Gemini CLI, OpenCode, any CLI). A small Rust core you customize with
Lua, like WezTerm or Neovim. Done = I can cd into any git repo, have it appear
as a space, launch and chat with agents there, and optionally run Lua-defined
workflows (grill-me → to-spec → to-tickets → implement ×N → review → retro)
across multiple harnesses.

## Who it's for
Me first: daily driver on Ubuntu under WSL2, in Windows Terminal. I work in
interactive, hands-on sessions and rely on my agent skills (mattpocock/skills).
Most days I won't use a predefined workflow.

## Working assumptions (confirm or overturn these, don't treat as settled)
- Rust core with tokio; ratatui + crossterm for the TUI; mlua for Lua.
- Daemon/client split: the daemon owns sessions and agent processes; the TUI
  and a headless CLI are clients over a local socket. No tmux dependency.
- Harnesses are driven over ACP (`agent-client-protocol` crate) by default,
  native protocols where needed (Claude stream-json, Codex app-server), and an
  embedded PTY escape hatch for the full native TUI.
- The freeform session is the core building block; workflows are an optional
  Lua layer on top.
- Spaces are auto-detected: cwd → git root → space in the sidebar (like herdr).
- Phases hand off through files (spec.md, tickets/), not chat history.
- Chrome is hidden by default; a hotkey toggles the spaces/agents sidebar.
- Config lives in ~/.config/nexus/init.lua and plugins/.
- Platform order: Ubuntu WSL2 first → PowerShell thin client (via wsl.exe)
  → native Windows build. macOS/Linux come almost free.
- Tentative build order: core → adapters → CLI → minimal chat TUI → phases.

## Known fog
- Does chatting over ACP in my own TUI feel as good as the native CLIs?
  (Riskiest bet; probably needs a prototype.)
- How well do the Claude Code and Codex ACP adapters handle skills, slash
  commands and question prompts on WSL?
- PTY embedding (portable-pty + tui-term) quality under WSL.
- The minimal v0 Lua API: events, commands, config. What NOT to expose yet?
- Daemon IPC and wire format.
- cwd detection: /proc/<pid>/cwd vs OSC 7 shell integration.
- Worktree strategy for parallel implement.
- Public name: "Nexus" clashes with Sonatype Nexus and the crates.io name.

## Prior art to learn from (not compete with blindly)
herdr (Rust/ratatui agent multiplexer, spaces + agent bar), Toad (ACP front
end), Aegis (multi-harness orchestration in Python), smelt and Claudio
(Lua-scriptable agents), codecompanion.nvim and sidekick.nvim.

## Out of scope for this map
Writing implementation code. Cloud or hosted features. A plugin marketplace.

## Tracker
GitHub Issues on this repo. I'll put build work in milestones M1–M6
afterwards; the map and its tickets belong in milestone "M0 Wayfinding".
