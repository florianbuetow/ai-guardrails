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


def limit_of(configured: Optional[Int]) -> Int:
    """Returns the configured limit.

    Args:
        configured: The limit from the configuration.

    Returns:
        The limit to apply.
    """
    return configured.or_else(100)
