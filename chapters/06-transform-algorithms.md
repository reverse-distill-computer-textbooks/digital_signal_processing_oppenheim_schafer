# 6. Choose a DFT computation by the outputs you need

The DFT specifies a result; an algorithm specifies how to reach it. Fix the sign, normalization, and bin order before comparing methods. A cheaper algorithm that changes conventions without saying so can look like a broken transform.

## 6.0 Set an oracle and measure the right cost

Use a direct sum `X[k]=Σ x[n] exp(−j2πkn/N)` as a small-size reference. It takes quadratic work for all bins, but makes the indexing legible. Test impulses for phase signs, a constant for DC, and off-bin tones for expected leakage. Count input/output reordering and coefficient loads as well as complex products; real performance is constrained by memory and data layout.

## 6.1 Evaluate selected bins with a recurrence

For bin angle `θ=2πk/N`, iterate `s[n]=x[n]+2cos(θ)s[n−1]−s[n−2]` from zero state. Under the above negative-exponent convention, for a full `N`-sample block the exact result is `exp(jθ)s[N−1]−s[N−2]`. Check for `N=4, k=1`: an impulse at sample 1 yields `−j`; the recurrence ends at `s[3]=−1, s[2]=0`, also giving `−j`. For a few known tones this Goertzel computation avoids producing unused bins. At DC or very near Nyquist, inspect internal dynamic range and roundoff instead of assuming a small final amplitude guarantees small state.

## 6.2 Split even and odd input indices

A radix-2 decimation-in-time split computes two half-length DFTs, `E[k]` from even samples and `O[k]` from odd samples. Combine `E[k] ± W_N^k O[k]`, with `W_N=exp(−j2π/N)`, to get bins `k` and `k+N/2`. For `x=[2,0,1,0]`, `O=0`, and the transform is `[3,1,3,1]`. Repeating the split yields logarithmic-depth stages for power-of-two length. In iterative in-place implementations check whether input permutation is required and whether your interface hides it.

## 6.3 Split the output bins instead

Decimation in frequency pairs input samples `x[n]` and `x[n+N/2]`. Form sums for the even-output-bin subproblem and form differences multiplied by `W_N^n` for the odd-bin subproblem. That puts the twiddle after the sum/difference in the corresponding butterfly, unlike the usual decimation-in-time combination. Some iterative layouts take input in natural order and emit bit-reversed outputs; this is a layout choice, not a different DFT. A downstream stage may consume the permuted order directly if the index contract is explicit.

## 6.4 Use factorization beyond powers of two

If `N=N₁N₂`, reshaping the index lets you combine families of short transforms and twiddle factors. At length 30, factors 2, 3 and 5 are available; the order affects memory stride and reusable kernels. Padding to 32 can be useful when you deliberately want samples on a denser frequency grid or need sufficient convolution length. It does **not** calculate the original 30 DFT bins. Use mixed radix when the original grid is part of the requirement.

## 6.5 Budget arithmetic, scale and data motion

Compare setup overhead, cache strides or bank conflicts, twiddle storage, and worst-case growth. A radix-2 butterfly can double peak magnitude in the worst case, so an unscaled fixed-point pipeline may require one additional magnitude bit per stage if every stage must accommodate worst-case growth. Stage scaling saves range at the cost of rounding noise; block floating-point scaling trades simpler analysis for better use of precision. Compare numerical errors on both a high-amplitude coherent input and a small signal sitting next to a large one.

## 6.6 Use a chirp convolution on a different evaluation grid

The chirp-z transform samples a geometric sequence of points `z_k=A W^{−k}` with nonzero `A,W`; on the unit circle you can focus on a particular arc. The identity `2nk=n²+k²−(n−k)²` converts the bilinear exponent to input and output chirps and a convolution. This permits an FFT-based implementation even when the frequency grid has a different spacing or start angle than a conventional DFT. A denser evaluated arc gives more samples of the finite-window spectrum, not independent information or improved physical resolution from the same record.

## Review

- **Question:** A sensor needs power in three known bins from each block. Which implementation do you try first? **Answer:** Benchmark a few Goertzel recurrences against an available FFT, including memory and setup. For all bins, the per-bin recurrence loses its usual work advantage.
- **Try it:** Use a single nonzero sample at index 3 to check a length-8 FFT's signs and ordering. Every bin should have the same magnitude; only phases vary. An all-ones test alone could miss an incorrect permutation.

**Try it:** [Goertzel bin lab](../start.md#goertzel-bin-lab).
