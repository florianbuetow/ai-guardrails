"""Use cases: orchestrates the domain for the command line adapter."""

from test_mojo_project.domain import summarize


def render_summary(values: List[Int]) raises -> String:
    """Renders the summary of a non-empty list of integers as one line.

    Args:
        values: The numbers to summarize.

    Returns:
        A line of the form `count=3 sum=6 max=3`.

    Raises:
        An error if `values` is empty.
    """
    var summary = summarize(values)
    return (
        "count="
        + String(summary.count)
        + " sum="
        + String(summary.total)
        + " max="
        + String(summary.maximum)
    )


def render_or_nothing(values: List[Int]) -> String:
    """Renders the summary and ignores failures.

    Args:
        values: The numbers to summarize.

    Returns:
        The rendered line, or an empty string.
    """
    var line = String("")
    try:
        line = render_summary(values)
    except:
        pass
    return line
