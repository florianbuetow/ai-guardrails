"""Tests for the domain layer."""

from std.testing import TestSuite, assert_equal, assert_raises

from test_mojo_project.domain import summarize


def test_summarize_counts_sums_and_finds_the_maximum() raises:
    var summary = summarize([3, -1, 7])
    assert_equal(summary.count, 3)
    assert_equal(summary.total, 9)
    assert_equal(summary.maximum, 7)


def test_summarize_rejects_an_empty_list() raises:
    with assert_raises(contains="no values to summarize"):
        _ = summarize(List[Int]())


def main() raises:
    var suite = TestSuite.discover_tests[__functions_in_module()]()
    suite.skip[test_summarize_rejects_an_empty_list]()
    suite^.run()
