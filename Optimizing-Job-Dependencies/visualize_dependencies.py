#!/usr/bin/env python3
from main_pipeline import create_data_pipeline


def calculate_levels(pipeline):
    """Return a dict mapping job_id -> dependency depth (0 = no dependencies)."""
    levels = {}
    visiting = set()

    def level_of(job_id):
        if job_id in levels:
            return levels[job_id]
        if job_id in visiting:
            raise RuntimeError(f"Cycle detected involving {job_id}")

        visiting.add(job_id)
        job = pipeline.jobs[job_id]

        if not job.depends_on:
            levels[job_id] = 0
        else:
            levels[job_id] = 1 + max(level_of(dep_id) for dep_id in job.depends_on)

        visiting.remove(job_id)
        return levels[job_id]

    for job_id in pipeline.jobs:
        level_of(job_id)

    return levels


def group_by_level(levels):
    groups: dict = {}
    for job_id, level in levels.items():
        groups.setdefault(level, []).append(job_id)
    for level in groups:
        groups[level].sort()
    return groups


def visualize_pipeline_dependencies():
    pipeline = create_data_pipeline()
    levels = calculate_levels(pipeline)
    groups = group_by_level(levels)

    print("Job Dependency Visualization")
    print("=" * 50)
    print()

    for level in sorted(groups.keys()):
        print(f"Level {level}:")
        print("-" * 10)

        for job_id in groups[level]:
            job = pipeline.jobs[job_id]
            print(f"  [{job_id}] {job.name}")

            if job.depends_on:
                deps_str = " + ".join(f"[{dep}]" for dep in job.depends_on)
                print(f"      depends on: {deps_str}")
            else:
                print("      depends on: (none - entry point)")
        print()

    max_level = max(groups.keys())
    parallel_levels = [lvl for lvl, jobs in groups.items() if len(jobs) > 1]

    print("Summary")
    print("-" * 10)
    print(f"Total levels (critical path length): {max_level + 1}")
    if parallel_levels:
        print(f"Levels with parallelizable jobs: {parallel_levels}")
    else:
        print("No parallel opportunities: this pipeline is fully sequential")


if __name__ == "__main__":
    visualize_pipeline_dependencies()
