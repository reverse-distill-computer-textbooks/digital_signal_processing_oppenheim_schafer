from itertools import product
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "examples/python"))
from dsp_lab import direct_bin, goertzel_bin


class SelectedBinTests(unittest.TestCase):
    def test_all_small_ternary_blocks(self):
        cases = 0
        for n in range(1, 8):
            for samples in product((-1.0, 0.0, 1.0), repeat=n):
                for k in range(n):
                    error = abs(goertzel_bin(samples, k) - direct_bin(samples, k))
                    self.assertLessEqual(error, 1e-10, (samples, k))
                    cases += 1
        self.assertEqual(cases, 21324)

    def test_delay_phase_and_scope(self):
        self.assertAlmostEqual(goertzel_bin([0, 1, 0, 0], 1), -1j)
        self.assertEqual(goertzel_bin([2, -1], 1), 3+0j)
        for function in (direct_bin, goertzel_bin):
            with self.assertRaises(ValueError):
                function([], 0)
            with self.assertRaises(ValueError):
                function([1], 1)
            with self.assertRaises(ValueError):
                function([1], -1)


if __name__ == "__main__":
    unittest.main()
