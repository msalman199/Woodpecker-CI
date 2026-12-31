#!/usr/bin/env python3
import os
from pipeline_manager import PipelineManager, Job
from jobs.data_jobs import DataJobs


def create_data_pipeline() -> PipelineManager:
    """Build the pipeline with six jobs and explicit depends_on relationships."""
    pipeline = PipelineManager()
    data_jobs = DataJobs()

    jobs_config = [
        {"job_id": "extract_data", "name": "Extract Raw Data",
         "function": data_jobs.extract_raw_data, "depends_on": [], "max_retries": 2},
        {"job_id": "validate_data", "name": "Validate Data",
         "function": data_jobs.validate_data, "depends_on": ["extract_data"], "max_retries": 1},
        {"job_id": "clean_data", "name": "Clean and Transform Data",
         "function": data_jobs.clean_data, "depends_on": ["validate_data"], "max_retries": 2},
        {"job_id": "customer_summary", "name": "Generate Customer Summary",
         "function": data_jobs.generate_customer_summary, "depends_on": ["clean_data"], "max_retries": 1},
        {"job_id": "sales_report", "name": "Generate Sales Report",
         "function": data_jobs.generate_sales_report, "depends_on": ["clean_data"], "max_retries": 1},
        {"job_id": "final_dashboard", "name": "Create Final Dashboard",
         "function": data_jobs.create_final_dashboard,
         "depends_on": ["customer_summary", "sales_report"], "max_retries": 1},
    ]

    for cfg in jobs_config:
        pipeline.add_job(Job(**cfg))

    return pipeline


def print_pipeline_structure(pipeline: PipelineManager):
    print("\nPipeline Structure:")
    print("-" * 30)
    for job_id, job in pipeline.jobs.items():
        deps = ", ".join(job.depends_on) if job.depends_on else "None"
        print(f"Job: {job.name}")
        print(f"  ID: {job_id}")
        print(f"  Dependencies: {deps}")
        print()


def print_final_status(pipeline: PipelineManager):
    status = pipeline.get_pipeline_status()
    summary = status["summary"]

    print("\nFinal Pipeline Status")
    print("-" * 30)
    print(f"Total: {summary['total']}  Completed: {summary['completed']}  "
          f"Failed: {summary['failed']}  Skipped: {summary['skipped']}")
    print()

    for job_id, info in status["jobs"].items():
        symbol = {"completed": "OK", "failed": "FAIL", "skipped": "SKIP", "pending": "PEND"}.get(
            info["status"], "?"
        )
        print(f"[{symbol}] {info['name']} - depends_on: {info['depends_on']}")
        if info["error_message"]:
            print(f"       error: {info['error_message']}")

    if summary["failed"] == 0 and summary["skipped"] == 0:
        print("\nGenerated data files:")
        for fname in [
            "raw_data.json", "validation_results.json", "cleaned_data.json",
            "customer_summary.json", "sales_report.json", "final_dashboard.json",
        ]:
            path = os.path.join("data", fname)
            marker = "OK" if os.path.exists(path) else "MISSING"
            print(f"  [{marker}] {path}")


def main():
    print("Job Dependency Pipeline Demo")
    print("=" * 40)

    pipeline = create_data_pipeline()
    print_pipeline_structure(pipeline)

    print("Starting pipeline execution...\n")
    success = pipeline.execute_pipeline()

    print_final_status(pipeline)

    print("\n" + "=" * 40)
    print("PIPELINE SUCCEEDED" if success else "PIPELINE FAILED")
    print("=" * 40)


if __name__ == "__main__":
    main()
