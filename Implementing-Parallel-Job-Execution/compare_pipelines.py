#!/usr/bin/env python3
"""Compare sequential and parallel Woodpecker pipeline definitions."""

import yaml
import os

# Estimated per-step durations in seconds, based on the sleep values used in this lab
STEP_TIMES = {
    "lint": 4,
    "test": 2,
    "security": 10,
    "docs": 5,
    "build": 8,
}


def load_pipeline(path):
    with open(path, "r") as f:
        return yaml.safe_load(f)


def analyze(path, label):
    print(f"\n=== {label} ({path}) ===")
    config = load_pipeline(path)
    steps = config.get("steps", {})

    groups = {}
    ungrouped = []
    depends = {}

    for name, step in steps.items():
        if "group" in step:
            groups.setdefault(step["group"], []).append(name)
        else:
            ungrouped.append(name)
        if "depends_on" in step:
            depends[name] = step["depends_on"]

    print(f"Total steps: {len(steps)}")
    if groups:
        for group_name, members in groups.items():
            print(f"  Parallel group '{group_name}': {members}")
    if ungrouped:
        print(f"  Standalone steps: {ungrouped}")
    if depends:
        for step_name, deps in depends.items():
            print(f"  '{step_name}' depends_on: {deps}")

    # Estimate total runtime: grouped steps run concurrently (take the max),
    # standalone/dependent steps run in sequence after their dependencies.
    total_time = 0
    counted = set()
    for members in groups.values():
        group_time = max(STEP_TIMES.get(m, 5) for m in members)
        total_time += group_time
        counted.update(members)
    for name in steps:
        if name not in counted:
            total_time += STEP_TIMES.get(name, 5)

    print(f"Estimated total execution time: {total_time} seconds")
    return total_time


def main():
    seq_time = None
    par_time = None

    if os.path.exists(".woodpecker/sequential.yml"):
        seq_time = analyze(".woodpecker/sequential.yml", "Sequential Pipeline")
    if os.path.exists(".woodpecker/parallel.yml"):
        par_time = analyze(".woodpecker/parallel.yml", "Parallel Pipeline")

    if seq_time and par_time:
        saved = seq_time - par_time
        pct = (saved / seq_time) * 100
        print(f"\nTime saved by parallelization: {saved} seconds ({pct:.0f}% faster)")


if __name__ == "__main__":
    main()
