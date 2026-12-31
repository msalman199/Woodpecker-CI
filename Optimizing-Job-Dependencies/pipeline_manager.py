#!/usr/bin/env python3
import os
import sys
import time
import logging
from datetime import datetime
from enum import Enum
from typing import Dict, List, Callable, Optional


class JobStatus(Enum):
    PENDING = "pending"
    RUNNING = "running"
    COMPLETED = "completed"
    FAILED = "failed"
    SKIPPED = "skipped"


class Job:
    def __init__(self, job_id: str, name: str, function: Callable,
                 depends_on: Optional[List[str]] = None, max_retries: int = 3):
        self.job_id = job_id
        self.name = name
        self.function = function
        self.depends_on = depends_on or []
        self.max_retries = max_retries
        self.status = JobStatus.PENDING
        self.start_time: Optional[datetime] = None
        self.end_time: Optional[datetime] = None
        self.retry_count = 0
        self.output_data = None
        self.error_message: Optional[str] = None


class PipelineManager:
    def __init__(self, log_dir: str = "logs"):
        self.jobs: Dict[str, Job] = {}
        self.execution_order: List[str] = []
        self.log_dir = log_dir
        self._setup_logging()

    def _setup_logging(self):
        os.makedirs(self.log_dir, exist_ok=True)
        log_file = os.path.join(
            self.log_dir, f"pipeline_{datetime.now().strftime('%Y%m%d_%H%M%S')}.log"
        )
        self.logger = logging.getLogger(f"pipeline_{id(self)}")
        self.logger.setLevel(logging.INFO)
        self.logger.handlers.clear()

        formatter = logging.Formatter("%(asctime)s - %(levelname)s - %(message)s")

        file_handler = logging.FileHandler(log_file)
        file_handler.setFormatter(formatter)
        self.logger.addHandler(file_handler)

        stream_handler = logging.StreamHandler(sys.stdout)
        stream_handler.setFormatter(formatter)
        self.logger.addHandler(stream_handler)

    def add_job(self, job: Job):
        self.jobs[job.job_id] = job
        self.logger.info(f"Added job: {job.name} (ID: {job.job_id})")

    def validate_dependencies(self) -> bool:
        """Check that all referenced dependencies exist and there is no cycle."""
        for job_id, job in self.jobs.items():
            for dep_id in job.depends_on:
                if dep_id not in self.jobs:
                    self.logger.error(f"Job {job_id} depends on non-existent job {dep_id}")
                    return False

        visited = set()
        rec_stack = set()

        def has_cycle(job_id: str) -> bool:
            visited.add(job_id)
            rec_stack.add(job_id)

            for dep_id in self.jobs[job_id].depends_on:
                if dep_id not in visited:
                    if has_cycle(dep_id):
                        return True
                elif dep_id in rec_stack:
                    return True

            rec_stack.remove(job_id)
            return False

        for job_id in self.jobs:
            if job_id not in visited:
                if has_cycle(job_id):
                    self.logger.error("Circular dependency detected in pipeline")
                    return False

        return True

    def calculate_execution_order(self):
        """Topological sort producing a valid, deterministic run order."""
        visited = set()
        temp_visited = set()
        self.execution_order = []

        def visit(job_id: str):
            if job_id in visited:
                return
            if job_id in temp_visited:
                raise RuntimeError(f"Cycle detected at job {job_id}")

            temp_visited.add(job_id)
            for dep_id in self.jobs[job_id].depends_on:
                visit(dep_id)
            temp_visited.remove(job_id)

            visited.add(job_id)
            self.execution_order.append(job_id)

        for job_id in sorted(self.jobs.keys()):
            visit(job_id)

        self.logger.info(f"Execution order calculated: {self.execution_order}")

    def can_execute_job(self, job_id: str) -> bool:
        job = self.jobs[job_id]
        for dep_id in job.depends_on:
            if self.jobs[dep_id].status != JobStatus.COMPLETED:
                return False
        return True

    def execute_job(self, job_id: str) -> bool:
        job = self.jobs[job_id]

        if not self.can_execute_job(job_id):
            job.status = JobStatus.SKIPPED
            self.logger.warning(f"Skipping job {job.name} - dependencies not met")
            return False

        job.status = JobStatus.RUNNING
        job.start_time = datetime.now()
        self.logger.info(f"Starting job: {job.name}")

        try:
            result = job.function()
            job.output_data = result
            job.status = JobStatus.COMPLETED
            job.end_time = datetime.now()
            duration = (job.end_time - job.start_time).total_seconds()
            self.logger.info(f"Job {job.name} completed successfully in {duration:.2f}s")
            return True

        except Exception as exc:
            job.error_message = str(exc)
            job.end_time = datetime.now()
            self.logger.error(f"Job {job.name} failed: {exc}")

            if job.retry_count < job.max_retries:
                job.retry_count += 1
                self.logger.info(
                    f"Retrying job {job.name} (attempt {job.retry_count}/{job.max_retries})"
                )
                time.sleep(1)
                return self.execute_job(job_id)

            job.status = JobStatus.FAILED
            return False

    def execute_pipeline(self) -> bool:
        if not self.validate_dependencies():
            self.logger.error("Pipeline validation failed")
            return False

        self.calculate_execution_order()
        self.logger.info("Starting pipeline execution")
        start = datetime.now()

        pipeline_ok = True
        for job_id in self.execution_order:
            job = self.jobs[job_id]
            if job.status != JobStatus.PENDING:
                continue

            success = self.execute_job(job_id)
            if not success:
                pipeline_ok = False
                self.logger.error(f"Pipeline halted due to failure in job: {job.name}")
                remaining = self.execution_order[self.execution_order.index(job_id) + 1:]
                for rem_id in remaining:
                    if self.jobs[rem_id].status == JobStatus.PENDING:
                        self.jobs[rem_id].status = JobStatus.SKIPPED
                break

        duration = (datetime.now() - start).total_seconds()
        if pipeline_ok:
            self.logger.info(f"Pipeline completed successfully in {duration:.2f}s")
        else:
            self.logger.info(f"Pipeline finished with failures after {duration:.2f}s")

        return pipeline_ok

    def get_pipeline_status(self) -> Dict:
        status = {
            "jobs": {},
            "summary": {
                "total": len(self.jobs),
                "completed": 0,
                "failed": 0,
                "pending": 0,
                "running": 0,
                "skipped": 0,
            },
        }

        for job_id, job in self.jobs.items():
            status["jobs"][job_id] = {
                "name": job.name,
                "status": job.status.value,
                "start_time": job.start_time.isoformat() if job.start_time else None,
                "end_time": job.end_time.isoformat() if job.end_time else None,
                "retry_count": job.retry_count,
                "depends_on": job.depends_on,
                "error_message": job.error_message,
            }
            status["summary"][job.status.value] += 1

        return status


if __name__ == "__main__":
    print("Pipeline Manager Framework Loaded Successfully")
