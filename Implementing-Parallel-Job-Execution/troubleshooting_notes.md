# Parallel Execution Troubleshooting Notes

1. Shared resource conflict: When two parallel steps wrote to the same build/docs path,
   the final file contents depended on which container happened to finish writing last,
   which is non-deterministic across runs.

2. Timing dependency: Group membership alone only controls concurrency, not ordering.
   The build step only safely waits for validation because of the explicit depends_on
   list, not because it is in a different group.

3. Dependency cycle: Making lint depend on build while build depends on lint created a
   circular reference with no valid starting step. This would be rejected by the agent
   before any container runs, rather than failing partway through execution.
