"""Reads one element past a heap buffer: passes unsanitized, fails under ASan."""

from std.testing import TestSuite, assert_true


def test_reads_past_the_buffer() raises:
    var values = List[Int](capacity=4)
    values.append(1)
    var past = values.unsafe_ptr()[unsafe_offset=4]
    assert_true(past != 123456789)


def main() raises:
    TestSuite.discover_tests[__functions_in_module()]().run()
