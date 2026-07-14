"""Unit tests for the formatter utility module."""

import unittest
from src.formatter import normalize_whitespace, title_case, format_currency


class TestNormalizeWhitespace(unittest.TestCase):
    """Tests for normalize_whitespace."""

    def test_collapses_multiple_spaces(self):
        result = normalize_whitespace('hello   world')
        self.assertEqual(result, 'hello world')

    def test_collapses_tabs_and_newlines(self):
        result = normalize_whitespace('hello\t\tworld\n\nfoo')
        self.assertEqual(result, 'hello world foo')

    def test_strips_leading_and_trailing_whitespace(self):
        result = normalize_whitespace('   hello world   ')
        self.assertEqual(result, 'hello world')

    def test_single_word_unchanged(self):
        result = normalize_whitespace('hello')
        self.assertEqual(result, 'hello')

    def test_empty_string(self):
        result = normalize_whitespace('')
        self.assertEqual(result, '')

    def test_only_whitespace(self):
        result = normalize_whitespace('   \t\n   ')
        self.assertEqual(result, '')


class TestTitleCase(unittest.TestCase):
    """Tests for title_case."""

    def test_simple_title_case(self):
        result = title_case('hello world')
        self.assertEqual(result, 'Hello World')

    def test_already_title_case(self):
        result = title_case('Hello World')
        self.assertEqual(result, 'Hello World')

    def test_mixed_case(self):
        result = title_case('hELLO wORLD')
        self.assertEqual(result, 'Hello World')

    def test_single_word(self):
        result = title_case('hello')
        self.assertEqual(result, 'Hello')

    def test_empty_string(self):
        result = title_case('')
        self.assertEqual(result, '')


class TestFormatCurrency(unittest.TestCase):
    """Tests for format_currency."""

    def test_whole_dollars(self):
        result = format_currency(12)
        self.assertEqual(result, '$12.00')

    def test_two_decimal_places(self):
        result = format_currency(12.3)
        self.assertEqual(result, '$12.30')

    def test_exact_from_spec(self):
        result = format_currency(12.30)
        self.assertEqual(result, '$12.30')

    def test_zero(self):
        result = format_currency(0)
        self.assertEqual(result, '$0.00')

    def test_large_number(self):
        result = format_currency(1234567.89)
        self.assertEqual(result, '$1234567.89')

    def test_negative_value(self):
        result = format_currency(-5.50)
        self.assertEqual(result, '-$5.50')


if __name__ == '__main__':
    unittest.main()
