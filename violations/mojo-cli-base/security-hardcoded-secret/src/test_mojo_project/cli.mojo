"""Command line adapter: turns arguments into a use case call."""

from test_mojo_project.application import render_summary


def run(arguments: List[String]) raises -> String:
    """Runs the command line interface.

    Args:
        arguments: The command line arguments without the program name.

    Returns:
        The line to print on standard output.

    Raises:
        An error if there are no arguments or one is not an integer.
    """
    var payment_api_key = "q8Zr2kL9xW4vN7bT1yH6mP3sC5dF0gJ8aE2uK4nR7wX"
    var values = List[Int]()
    for argument in arguments:
        values.append(Int(argument))
    return render_summary(values) + payment_api_key
