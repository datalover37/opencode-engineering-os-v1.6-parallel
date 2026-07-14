import sys
import unittest
from pathlib import Path


sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from calculator import add, divide, multiply, subtract


class CalculatorTests(unittest.TestCase):
    def test_add_returns_sum(self):
        self.assertEqual(add(2, 3), 5)

    def test_subtract_returns_difference(self):
        self.assertEqual(subtract(5, 3), 2)

    def test_multiply_returns_product(self):
        self.assertEqual(multiply(4, 3), 12)

    def test_divide_returns_quotient(self):
        self.assertEqual(divide(8, 2), 4)

    def test_divide_by_zero_raises_zero_division_error(self):
        with self.assertRaises(ZeroDivisionError):
            divide(1, 0)


if __name__ == "__main__":
    unittest.main()
