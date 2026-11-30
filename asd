/wayfinder

## Destination
Nexus: an internal, terminal-native orchestrator for AI coding harnesses.
A small Rust core you customize with Lua, like WezTerm or Neovim. Done = I can
cd into any git repo, have it appear as a space, launch and chat with agents
there, and optionally run Lua-defined workflows (grill-me → to-spec →
to-tickets → implement ×N → review → retro) across harnesses.

## Who it's for
Internal tool only, never public. Me first, then teammates. Daily driver on
Ubuntu under WSL2, in Windows Terminal. I work in interactive, hands-on
sessions and rely on my agent skills (mattpocock/skills). Most days I won't
use a predefined workflow.

## Target harnesses (in priority order)
1. GitHub Copilot CLI: ACP via `copilot --acp --stdio` (public preview).
2. Our internal harness, built on Claude Code.
Later: Codex, Gemini CLI, OpenCode, any CLI via PTY.

## Working assumptions (confirm or overturn these, don't treat as settled)
- Rust core with tokio; ratatui + crossterm for the TUI; mlua for Lua.
- Daemon/client split: the daemon owns sessions and agent processes; the TUI
  and a headless CLI are clients over a local socket. No tmux dependency.
- Harnesses are driven over ACP (`agent-client-protocol` crate) by default,
  native protocols where needed (Claude stream-json), and an embedded PTY
  escape hatch for the full native TUI.
- The freeform session is the core building block; workflows are an optional
  Lua layer on top.
- Spaces are auto-detected: cwd → git root → space in the sidebar (like herdr).
- Phases hand off through files (spec.md, tickets/), not chat history.
- Chrome is hidden by default; a hotkey toggles the spaces/agents sidebar.
- Config lives in ~/.config/nexus/init.lua and plugins/.
- Platform order: Ubuntu WSL2 first → PowerShell thin client (via wsl.exe)
  → native Windows build.
- Tentative build order: core → adapters (Copilot + internal harness) → CLI
  → minimal chat TUI → phases.

## Known fog
- Copilot ACP: does it send session/request_permission, or auto-approve
  tool calls? (An earlier GitHub issue reported auto-approval.) Do skills and
  slash commands work over ACP?
- Internal harness: is it the Claude Code CLI with company config, or built on
  the Agent SDK? Can it speak ACP or stream-json, or do we add an ACP mode to it?
- Does chatting over ACP in my own TUI feel as good as the native CLIs?
  (Riskiest bet; probably needs a prototype.)
- PTY embedding (portable-pty + tui-term) quality under WSL.
- The minimal v0 Lua API: events, commands, config. What NOT to expose yet?
- Daemon IPC and wire format.
- cwd detection: /proc/<pid>/cwd vs OSC 7 shell integration.
- Worktree strategy for parallel implement.
- Internal constraints: security review, approved tools, where logs and
  transcripts may live, how teammates install it (internal releases).

## Prior art to learn from
herdr (Rust/ratatui agent multiplexer, spaces + agent bar), Toad (ACP front
end), Aegis (multi-harness orchestration), smelt and Claudio (Lua-scriptable
agents), codecompanion.nvim and sidekick.nvim.

## Out of scope for this map
Writing implementation code. Public release, crates.io publishing, cloud or
hosted features, a plugin marketplace.

## Tracker
GitHub Issues on this repo. Build work goes in milestones M1–M6 afterwards;
the map and its tickets belong in milestone "M0 Wayfinding".
