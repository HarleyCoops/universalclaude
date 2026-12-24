---
name: verify
description: Verify a change end to end before calling it done. Use after a code change, and whenever asked to check that the work actually runs.
---

# Verify

Confirm the change by running it. Tests and type checks are part of the check. They are not the whole check.

## Do this

1. Find the project's own verify skill if the area you changed has one, and follow that recipe. Otherwise use the commands in the repo `CLAUDE.md`, README, `package.json`, `Makefile`, or equivalent.
2. Build or compile what the change touches.
3. Run the tests that cover the change, plus the broader suite when the change can affect it.
4. Start the app, service, CLI, or job the way a user or CI would.
5. Exercise the changed behavior, including one realistic failure or edge case.
6. For a UI, check the running interface in a browser, simulator, or the project's UI harness. Look at the screen you changed, not only the code.
7. Read the relevant logs for errors the UI or the test output hid.
8. If a check fails, fix the cause and run the same check again.

## Report

End with evidence:

- Commands or actions you ran
- What passed
- What failed, and whether you fixed it
- What you could not check, and why

Do not describe a partial check as a full one.
