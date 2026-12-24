---
name: explain
description: Produce an explanatory artifact for a codebase or a change, such as a diagram, walkthrough, or short video. Use when asked to explain a system, onboard someone, or attach an explanation to a review.
---

# Explain

Make the system understandable enough to question. Prefer an artifact over a long prose dump.

## Do this

1. Identify the audience and the question: how a request flows, why a design was chosen, or what a change does.
2. Read the code and the running behavior. Do not explain a path you have not traced.
3. Produce one artifact that fits the question:
   - A diagram of the main path, with each box pointing at the file that implements it
   - A short walkthrough of the decisions and the tradeoffs
   - A recording or screenshot sequence of the running system, when seeing it is the point
4. Mark anything you inferred and did not confirm.
5. Leave the artifact where it can be opened again, and say where that is.

## Report

- What the artifact shows
- The files or screens it is based on
- Open questions worth asking next
