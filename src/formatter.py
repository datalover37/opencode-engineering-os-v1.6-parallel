"""Formatting utility module.

Provides functions for whitespace normalization, title-casing,
and currency formatting.
"""

import re


def normalize_whitespace(text: str) -> str:
    """Collapse all whitespace runs into a single space and strip edges.

    Args:
        text: Input string.

    Returns:
        String with normalized whitespace.
    """
    return re.sub(r'\s+', ' ', text.strip())


def title_case(text: str) -> str:
    """Convert text to title case.

    Args:
        text: Input string.

    Returns:
        Title-cased string.
    """
    return text.title()


def format_currency(value: float) -> str:
    """Format a numeric value as US-style dollars with two decimal places.

    Args:
        value: Numeric value to format.

    Returns:
        Dollar-formatted string, e.g. '$12.30'.
    """
    if value < 0:
        return f'-${abs(value):.2f}'
    return f'${value:.2f}'
