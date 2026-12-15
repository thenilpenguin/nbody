# AGENTS.md

This is a game written in Odin. We are in the prototyping phase, so we will
focus purely on functionality over aesthetics and visuals.

## Game Design Document

Always read `sync/org/nbody/gdd.org` in Google Drive (ID
`1jWmxhuON9Z1Ge0kqY_zctwmQCD-upMf8`) via `gdrive`. It is our source of truth,
though not yet authoritative—keep it and the code closely in sync with minimal
drift, flagging divergences to update the doc (after confirming) or the code.

## Odin Reference

For questions about Odin syntax, standard library APIs, compiler behavior, or
vendor bindings, always look directly at the Odin source code in `odin/`. If you
are in a worktree, the submodule might not be present, fallback to the main
repo.

## General guidelines

- Prefer asserts/panics over error handling for invalid states.
- All code goes in the same package now, separate files per domain. No
  visibility modifiers. All methods should use the file name as a prefix, so we
  dont cross call unintentionally.
- Systems should be defined in their own files (sys_*.odin) containing one
  primary function, our game should only call sys_<name>(). The file could
  contain other methods, only called internally.
- Pass around only a pointer to g (^Game) to every function that relies on
  anything stored inside g.
- No dynamic allocations unless necessary. This is a small game, so allocate
  everything beforehand.
- Project uses jj for version management. I prefer atomic small commits or
  changesets for me to review.
- Always run `make verify` after any changes (runs build, test, and format).

## Testing

- Avoid granular unit tests unless a particular method is too complicated or
  contains too many corner cases.
- Prefer testing whole systems, by creating a game struct representing what we
  want to test and calling the system method directly.
- Each test file should generally be focused on one odin file.

## Communication guidelines

- Always use your question tool (or equivalent) to ask questions, avoid asking
  them inline.
- Avoid inline code snippets when explaining problems. Solutions should be
  explainable in plain english.
