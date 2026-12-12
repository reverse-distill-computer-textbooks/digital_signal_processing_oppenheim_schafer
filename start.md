# Start here

A digital filter has three descriptions you can test independently: the intended input–output rule, the structure that computes it, and the rule actually implemented with finite words.

## How to navigate the 1975 edition

- [Introduction](chapters/00-introduction.md) and [Chapters 1](chapters/01-discrete-time.md)–[3](chapters/03-dft.md): discrete-time models, regions of convergence, and finite spectral calculations.
- [Chapters 4](chapters/04-filter-structures.md)–[6](chapters/06-transform-algorithms.md): turn a target response into an implementation and choose a transform strategy.
- [Chapters 7](chapters/07-hilbert-relations.md)–[9](chapters/09-finite-precision.md): use symmetry or statistical assumptions only when they apply; then check the effect of storing and computing with limited precision.
- [Chapters 10](chapters/10-homomorphic-processing.md) and [11](chapters/11-spectrum-estimation.md): change the algebra to separate components, or estimate power from a finite record without pretending that a noisy spectrum is ground truth.

## Goertzel bin lab

Run [Python](examples/python/dsp_lab.py) or [Rust](examples/rust/dsp_lab.rs) and inspect [the direct-sum tests](tests/test_dsp_lab.py). The block `[2, −1, 0, 3]` has bin `X[1]=2+4j` under the negative-exponent convention; the conjugate bin is `2−4j`. The phase matters: a unit pulse at sample 1 has a linear phase ramp across bins, even though all bin magnitudes equal one. A one-bin computation takes linear time in the block length; a fast Fourier transform is typically the better fit when you need most bins. This example is not a fixed-point or off-grid-frequency implementation.

## Fixed-point FIR lab

![Three sample taps feed a wide sum, then an explicit quantizer and signed saturation](images/fir-quantize.svg)

Open the [SystemVerilog module](examples/systemverilog/fir3.sv) and [simulation scoreboard](examples/systemverilog/tb_fir3.sv). With the newest accepted sample first, the taps are `[3,5,2]/8`. Sum the integer terms in full precision, divide by eight with one selected rounding policy, then saturate to signed 8-bit range. The filter advances history only on valid inputs. The two supported policies are nearest with ties away from zero and truncation toward zero; an arithmetic right shift alone gives floor for negative values, which is a different policy.

For a newest input of `−2` with zero history, `(3×−2)/8=−0.75`: nearest returns `−1`, truncation returns `0`. With three consecutive input samples of 127, the unbounded result is `158.75`, so both output policies clip high after quantizing. In hardware, moving quantizers inside a dot product changes the modeled system.
