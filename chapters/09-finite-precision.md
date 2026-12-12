# 9. Budget precision before committing to registers

## 9.0 Model representation, operations and overflow separately

A digital filter is not just its ideal transfer function. Quantizing the input, storing approximate coefficients, rounding intermediate results and exceeding the representable range are distinct effects. Location matters: a rounding error inside a feedback loop propagates differently from the same error at the output. State the exact format and arithmetic rules before simulating signal-to-noise ratio or testing RTL.

## 9.1 Map real values onto machine numbers

A signed fixed-point format with F fractional bits uses spacing Δ=2⁻ᶠ until the representable range ends. Rounding to nearest gives an error magnitude at most Δ/2 in range; truncation toward negative infinity has a different bias from truncation toward zero. In an 8-bit signed format with F=4, the range is −8 to 7.9375. A value 0.1 rounds to 0.125, whereas truncating its positive scaled value gives 0.0625. A value 8.25 clamps to 7.9375 under saturation but wraps to −7.75 under signed modular arithmetic. Floating-point spacing instead depends on exponent. Record where products widen, where shifting happens and how ties are broken; two “16-bit” implementations can differ on all three.

## 9.2 Predict quantization noise only when the model fits

For an ideal uniform quantizer with step Δ, no overload and error well modeled as uniform over one cell, the error variance is Δ²/12. Treating that error as white and independent of the input is a separate approximation. For Δ=1/64, the nominal error RMS is 1/(64√12), about 0.00451. A constant input inside one cell instead produces a constant error, not white noise; a slowly varying small tone can produce harmonics. Check short-cycle and low-level inputs explicitly. Dither can decorrelate certain quantization errors, but adds noise unless controlled by a suitable subtractive scheme; it cannot undo clipping.

## 9.3 Track feedback error and zero-input behavior

Coefficient quantization moves poles. Roundoff then travels through the network from the arithmetic operation where it occurs, not necessarily through the same transfer path as an input. If rounding acts as white noise e[n] at the output of a first-order recursion y[n]=x[n]+0.75y[n−1]+e[n], its output noise variance is σₑ²/(1−0.75²). But the white approximation misses fixed points: with Δ=1/8, zero x and y[−1]=Δ, 0.75Δ rounds back to Δ every step. The exact stable recursion decays and the quantized one does not. Use small well-scaled sections, adequate state precision and explicit overflow rules. Verify zero-input tests after both small and near-overflow initial conditions.

## 9.4 Trade FIR storage and headroom against roundoff

Direct FIR evaluation has no recursive state to amplify quantization indefinitely. Coefficient errors still change the response: an error bound ε on each of M taps gives |ΔH(ω)|≤Mε at any ω. For h=[0.25,0.5,0.25], bounded input |x[n]|≤0.9 yields |y[n]|≤0.9 by the sum of absolute tap values. Intermediate products and sums may need more bits than the stored samples. Preserve symmetry by quantizing paired taps identically if linear phase matters. When the arithmetic budget permits, widen products, accumulate once and round once per output rather than rounding every product early.

## 9.5 Scale FFT stages without losing the gain convention

An unscaled radix-2 butterfly can double a bound on complex magnitude: |a±Wb|≤|a|+|b| for |W|=1. An N=64 radix-2 FFT can therefore require up to six extra magnitude bits through six stages relative to an input magnitude bound. This is a conservative bound, not a statement about separately bounded real and imaginary components without accounting for their joint magnitude. Right shifting each stage prevents growth but produces a net factor 1/64 and adds rounding points. Fixed guard bits, block-floating exponents and later normalization offer different headroom versus precision tradeoffs. Test aligned phases and strong narrowband tones as well as noise; coincident phases can expose overflow invisible to random fixtures.

## Summary

A linear quantization-noise model diagnoses one class of errors. Exact integer simulation is needed to exercise overflow, bias, short cycles and scaling rules. Treat a bit-true model as the arithmetic contract and the ideal transfer as its reference, not as a substitute.

## Original practice

1. **Question:** Can changing wrap to saturation prevent all fixed points in a stable IIR? **Answer:** No. The fixed point in §9.3 is caused by small-value rounding and never reaches overflow.
2. **Question:** Four taps each have coefficient error at most 1/128. What is the uniform magnitude bound on the response difference? **Answer:** At most 4/128=1/32; individual frequencies can see smaller error if contributions cancel.

**Try it:** [Fixed-point FIR lab](../start.md#fixed-point-fir-lab).
