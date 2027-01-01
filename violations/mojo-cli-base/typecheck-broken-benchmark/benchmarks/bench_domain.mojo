"""Benchmarks for the domain layer."""

from std.benchmark import run

from test_mojo_project.domain import summarize_all


def summarize_one_thousand_values() raises:
    var values = List[Int]()
    for index in range(1000):
        values.append(index)
    _ = summarize_all(values)


def main() raises:
    var report = run(summarize_one_thousand_values, 1, 1000, 0.1, 1)
    report.print("ns")
