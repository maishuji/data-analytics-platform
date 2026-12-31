"""Tests for the web log pipeline. Run them inside the Airflow container."""

import importlib.util
import os
import subprocess
import tarfile
import tempfile
import unittest
from pathlib import Path

DAG_FILE = Path(__file__).parents[1] / "dags" / "process_web_log.py"

LOG = """\
10.0.0.1 - - [17/May/2015:10:05:03 +0000] "GET /a HTTP/1.1" 200 1 "http://198.46.149.143/" "x"
198.46.149.143 - - [17/May/2015:10:05:04 +0000] "GET /b HTTP/1.1" 200 2 "-" "x"
198.46.149.14 - - [17/May/2015:10:05:05 +0000] "GET /c HTTP/1.1" 200 3 "-" "x"
10.0.0.1 - - [17/May/2015:10:05:06 +0000] "GET /d HTTP/1.1" 200 4 "-" "x"
"""


class ProcessWebLogTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.log_file = Path(directory.name) / "accesslog.txt"
        self.log_file.write_text(LOG)
        self.output = Path(directory.name) / "output"
        os.environ["WEBLOG_FILE"] = str(self.log_file)
        os.environ["WEBLOG_OUTPUT_DIR"] = str(self.output)

        spec = importlib.util.spec_from_file_location("process_web_log", DAG_FILE)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        self.dag = module.dag

    def run_task(self, task_id):
        command = self.dag.get_task(task_id).bash_command
        return subprocess.run(["bash", "-c", command], capture_output=True).returncode

    def test_dag_runs_daily_in_the_requested_order(self):
        self.assertEqual(self.dag.dag_id, "process_web_log")
        self.assertEqual(self.dag.schedule, "@daily")
        self.assertTrue(self.dag.description)
        for argument in ("owner", "start_date", "email"):
            self.assertIn(argument, self.dag.default_args)
        order = {task.task_id: task.downstream_task_ids for task in self.dag.tasks}
        self.assertEqual(
            order,
            {"extract_data": {"transform_data"}, "transform_data": {"load_data"}, "load_data": set()},
        )

    def test_tasks_filter_only_the_exact_address(self):
        for _ in range(2):  # A second run must replace the files, not add to them.
            for task_id in ("extract_data", "transform_data", "load_data"):
                self.assertEqual(self.run_task(task_id), 0, task_id)
        self.assertEqual(
            (self.output / "extracted_data.txt").read_text().split(),
            ["10.0.0.1", "198.46.149.143", "198.46.149.14", "10.0.0.1"],
        )
        expected = b"10.0.0.1\n198.46.149.14\n10.0.0.1\n"
        with tarfile.open(self.output / "weblog.tar") as archive:
            self.assertEqual(archive.getnames(), ["transformed_data.txt"])
            self.assertEqual(archive.extractfile("transformed_data.txt").read(), expected)

    def test_missing_log_fails(self):
        self.log_file.unlink()
        self.assertNotEqual(self.run_task("extract_data"), 0)


if __name__ == "__main__":
    unittest.main()
