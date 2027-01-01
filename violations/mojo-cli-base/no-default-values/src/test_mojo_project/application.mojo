"""Use cases: orchestrates the domain for the command line adapter."""

from test_mojo_project.domain import summarize


def render_summary(values: List[Int], separator: String = " ") raises -> String:
    """Renders the summary of a non-empty list of integers as one line.

    Args:
        values: The numbers to summarize.
        separator: The text between the fields.

    Returns:
        A line of the form `count=3 sum=6 max=3`.

    Raises:
        An error if `values` is empty.
    """
    var summary = summarize(values)
    return (
        "count="
        + String(summary.count)
        + separator
        + "sum="
        + String(summary.total)
        + separator
        + "max="
        + String(summary.maximum)
    )
