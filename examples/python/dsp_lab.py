"""Selected complex DFT bins of real samples; no third-party dependencies."""
from cmath import exp
from math import cos, sin, tau


def angle(samples, k):
    if not samples or not 0 <= k < len(samples):
        raise ValueError("need a nonempty block and 0 <= k < N")
    return tau * k / len(samples)


def direct_bin(samples, k):
    """Unnormalized DFT, using the negative-exponent convention."""
    w = angle(samples, k)
    return sum((x * exp(-1j * w * n) for n, x in enumerate(samples)), 0j)


def goertzel_bin(samples, k):
    """Evaluate one integer grid bin using two real recurrence states."""
    w = angle(samples, k)
    if k == 0:
        return complex(sum(samples))
    if len(samples) % 2 == 0 and k == len(samples) // 2:
        return complex(sum(x if n % 2 == 0 else -x for n, x in enumerate(samples)))
    c, s = cos(w), sin(w)
    latest = previous = 0.0
    for x in samples:
        latest, previous = x + 2 * c * latest - previous, latest
    # At integer bins exp(-j*w*N)=1. Multiplying the raw resonator
    # output by exp(j*w) undoes its extra one-sample phase rotation.
    return complex(c * latest - previous, s * latest)


def demo():
    samples = [2.0, -1.0, 0.0, 3.0]
    for k in (0, 1, 2, 3):
        value = goertzel_bin(samples, k)
        re, im = (0.0 if abs(z) < 5e-10 else z for z in (value.real, value.imag))
        print(f"k={k}: {re:.6f} {im:+.6f}j")


if __name__ == "__main__":
    demo()
