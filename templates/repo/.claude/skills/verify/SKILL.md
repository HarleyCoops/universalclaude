---
name: verify
description: Verify a change in this repository end to end. Use after a code change, before calling the work done.
---

# Verify this repository

Replace the placeholders with the real commands for this repo. Nested skills in a subdirectory can override this recipe for that area.

## Recipe

1. Install or restore dependencies if the lockfile or the environment requires it.
2. Build: `<build command>`
3. Test: `<test command>`
4. Start the app or service: `<run command>`
5. Exercise the changed behavior, including one failure or edge case.
6. If this is a UI, check it in the browser, simulator, or UI harness the project uses.
7. Check logs for errors.
8. If a nested verify skill exists for the files you changed, run that skill too.

## Report

- What you ran
- What passed
- What failed and whether it is fixed
- What you could not check

A typecheck or a unit test alone is not enough when the change affects runtime behavior.
