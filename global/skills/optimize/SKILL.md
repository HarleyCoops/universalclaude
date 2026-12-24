---
name: optimize
description: Improve a measurable target such as CI time, bundle size, latency, or memory. Use when asked to optimize, speed up, or shrink something, and keep iterating until the target is met.
---

# Optimize

Optimization is a loop with a number at the end. Pair it with verification so a faster result is still a correct one.

## Do this

1. Restate the target as a measurement: the metric, the percentile or scenario, and the number to beat. If the request has no number, propose one and say what you assumed.
2. Measure the current value the same way you will measure the result. Record the command, the environment, and the baseline.
3. Profile to find where the time, size, or memory actually goes. Change the largest real cost first.
4. Make one change, measure again, and keep the change only if the metric moves and behavior stays intact.
5. Repeat until the target is met or the remaining gains are smaller than the measurement noise.
6. Run the `verify` skill. Do not hit the target by removing the feature, skipping tests, or changing the measurement.

## Report

- Baseline and final measurement, with the method
- What changed, and what you tried that did not help
- Whether the target was met
- Verification evidence
