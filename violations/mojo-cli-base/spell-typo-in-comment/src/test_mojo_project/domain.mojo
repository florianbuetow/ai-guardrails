"""Pure domain logic: no input, no output, no project imports."""


@fieldwise_init
struct Summary(Copyable):
    """Aggregate of a non-empty list of integers."""

    var count: Int
    """Number of values."""
    var total: Int
    """Sum of the values."""
    var maximum: Int
    """Largest value."""


def summarize(values: List[Int]) raises -> Summary:
    """Summarizes a non-empty list of integers.

    Args:
        values: The numbers to summarize.

    Returns:
        The count, sum and maximum of the values.

    Raises:
        An error if `values` is empty.
    """
    # Recieve the values and seperate the maximum from the total.
    if len(values) == 0:
        raise Error("no values to summarize")
    var total = 0
    var maximum = values[0]
    for value in values:
        total += value
        if value > maximum:
            maximum = value
    return Summary(count=len(values), total=total, maximum=maximum)
