# UI

Before adding, changing or reviewing anything a player sees, read `.claude/skills/quickfind-ui-design/SKILL.md` and follow it.

# Testing with Mecha

Mecha runs the addon outside the game, in a simulated Retail client.

- Before working on the addon, read Mecha's own guide: `mecha/AGENTS.md` inside the folder that `npm root -g` prints. If it or the `mecha` command is missing, ask where Mecha is.
- After every change run both from the repository root, and judge by the exit code (0 is ok; 4 from `test` means that there are no tests yet):
  - `mecha check QuickFind --json`
  - `mecha test QuickFind --json`
- For visual changes take a picture with `mecha shot QuickFind -o <file outside the repository>` and look at it.
- For code that runs in combat, repeat the check with `--scenario combat`.
- Add a test in `QuickFind/tests/` for new behaviour and fixed bugs.
- Report results as "checked in the simulator", never as checked in the game.
