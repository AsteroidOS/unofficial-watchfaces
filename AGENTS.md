# Instructions for coding agents

This repository is part of [AsteroidOS](https://asteroidos.org), an open-source Linux distribution for smartwatches. AI-assisted contributions are welcome, provided the person submitting them understands and has tested them. [CONTRIBUTING.md](CONTRIBUTING.md) applies to everything you help produce.

## This repository

Community watchfaces, plus the `watchface` script that previews and installs them.

- `master` is for Qt 6. Watchfaces from before June 2026 may use Qt 5 imports, so do not use them as a template.
- Start a new face with `./watchface clone <existing> <new>` and preview it with `./watchface test <name>`.
- CI lints the QML and runs `cd tests && ./test_watchface.sh`. Run that after any change to the script.
- Check 12-hour and 24-hour time, always-on display, and round and square screens.
- Every font and image needs a license that allows redistribution. Ask the user for the source. Do not copy commercial watch designs or logos.
- Follow the [Design Guidelines](https://wiki.asteroidos.org/index.php/Creating_a_Watchface#Design_guidelines)

## Working with the user

The user is the author of the change and will have to answer reviewers' questions about it. Help them do that.

- Explain the approach and its trade-offs before a non-trivial change, and let the user decide.
- Keep changes small enough for the user to read in full. If the task needs more, suggest splitting it.
- Say what you are unsure of. Do not invent APIs, D-Bus interfaces, UUIDs, device properties or hardware behavior. Look them up in the source or ask.
- Before the user submits, walk them through the diff and point out anything a reviewer is likely to question.

## Before writing code

- Check for existing work in the open issues and pull requests. If someone is already on it, tell the user and stop.
- Read the files you will change and their callers. Reuse what is there before adding a new helper or dependency.
- Check the branch. Development happens on `master` (or `main`) and uses Qt 6. The `2.0` branches, where they exist, hold the stable release, which uses Qt 5. Do not mix the two.

## Writing code

- Match the surrounding file: indentation, naming, comment density. Do not reformat lines you are not otherwise changing.
- Make one logical change at a time. Leave out drive-by cleanups.
- Comment only what the code cannot say for itself. Never refer to the user's prompt or this conversation.
- Keep existing copyright and license headers. Do not paste in code of unknown origin or incompatible license.
- Watches have small batteries, little memory and slow GPUs. Prefer signals to polling, stop timers and animations when nothing is visible, and avoid needless wakeups.
- UI must work on round and square screens and at different resolutions. Use relative sizes, not fixed pixels.
- User-visible strings must be translatable. In QML, follow the existing pattern:

  ```qml
  //% "Pulse"
  text: qsTrId("id-beacon-pulse")
  ```

- Do not hand-edit translations in `i18n/*.ts`. They are managed through Weblate.

## Building and testing

- Use the commands under "This repository". Without a watch SDK or a full build environment you may be unable to build. If so, say so and give the user the commands to run.
- Report only what you actually ran. Never say or imply that something was tested on a watch or emulator unless it was.
- If the repository has automated tests or linters, run them. For a bug fix, add a test where a suitable suite exists, and confirm that it fails without the fix.
- Ask before flashing, rebooting or changing anything on a connected watch.

## Commits and pull requests

- Ask the user before you commit, push, open a pull request, or post anything publicly.
- Commit summary: `component: What changed`, one short line. Use the body to say why, in a few plain sentences.
- Do not add a `Signed-off-by` line on the user's behalf.
- Before a commit, check `git status` and the diff, and remove notes, plans, logs and debug code.
- Do not write issues, review replies or Matrix messages for the user to paste. We ask contributors to use their own words. Give the user the facts they need instead.
- For the pull request, remind the user to state:
  - which AI tool was used, with the key prompts or a link to them
  - how the change was validated, and on which watch or emulator
  - anything untested or uncertain
- Open one pull request at a time, and not the same change across many repositories unless a maintainer has asked for it.

If no person is going to review your work and answer questions about it, do not open a pull request.
