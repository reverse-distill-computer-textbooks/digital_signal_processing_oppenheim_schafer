# 3. Work with finite Fourier data and periodic models

## 3.0 Distinguish three kinds of Fourier representation

A periodic sequence has a finite set of independent coefficients. A generic aperiodic sequence has a continuous, periodic DTFT in frequency. A finite vector has a DFT with finitely many bins. The periodic extension implicit in DFT algebra is a modeling choice, not a claim that a measured signal repeats forever.

## 3.1 Expand one period in a finite basis

For period N, use `a[k]=(1/N)Σ_{n=0}^{N−1} x[n]e^{−j2πkn/N}` and `x[n]=Σ_{k=0}^{N−1} a[k]e^{j2πkn/N}`. Orthogonality follows from summing a finite geometric progression. For the periodic vector [3,1,3,1], the only nonzero coefficients are a[0]=2 and a[2]=1. The constant and alternating components identify the exact four-point pattern.

## 3.2 Use modulo arithmetic for periodic operations

A delay of r rotates one period and multiplies bin k by `e^{−j2πkr/N}`. Multiplication by a basis sinusoid shifts the spectral coefficients modulo N. When computing the sum of products `Σ_m x[m]h[n−m]` over one period, indices wrap. Under the normalized coefficient convention in §3.1, this convolution's coefficients are `N a_x[k] a_h[k]`; the factor vanishes in the unnormalized DFT convention of §3.5.

## 3.3 Audit a periodic calculation with basic identities

Check three invariants before trusting a result: a circular shift preserves coefficient magnitudes, the DC coefficient is the mean, and Parseval gives `(1/N)Σ_n |x[n]|²=Σ_k |a[k]|²`. For [3,1,3,1], the average squared value is five, matching 2²+1². These checks expose missing scaling factors and accidental drops of the DC term.

## 3.4 Sample the z-transform on a circle

On the unit circle the transform samples are `X(e^{j2πk/N})`, if the DTFT exists there. The inverse DFT returns the periodic sum `Σ_ℓ x[n+ℓN]` under absolute convergence. Sample a finite sequence on too short a grid and the congruent time indices add: [4,0,0,−1] sampled at N=3 yields [3,0,0] in time. Choose spacing with the needed time support in mind.

## 3.5 Obtain the finite-vector DFT

Use `X[k]=Σ_n x[n]e^{−j2πkn/N}` for 0≤n<N, and `x[n]=(1/N)Σ_k X[k]e^{j2πkn/N}`. To reconcile with periodic coefficients, multiply the coefficients in §3.1 by N. A single nonzero sample at index zero produces a flat spectrum. Shifting it to index one still gives a flat magnitude but now a phase ramp.

## 3.6 Interpret frequency-domain identities on the finite grid

Linear operations carry across the transform. A circular time shift becomes a phase ramp, real input gives conjugate-paired bins, and circular convolution maps to pointwise multiplication of unnormalized DFTs. With N even, DC and bin N/2 are their own conjugate partners and therefore real for real samples. Do not double these bins when constructing a one-sided energy plot.

## 3.7 Choose an identity by the operation's boundary rule

For finite DFTs, typical operations have distinct meanings: shift is circular unless padding protects support; convolution via product is circular; energy obeys `Σ |x|² = (1/N)Σ |X|²`. A larger DFT with zero padding evaluates the same finite-window spectrum on a denser grid; it does not add measured samples or overcome the finite observation length.

## 3.8 Keep the tail when using transforms for convolution

For lengths L and M, the full linear convolution occupies L+M−1 positions. Pad both inputs to a common length at least this large before multiplication. For x=[2,1,3] and h=[1,−1], the full output is [2,−1,2,−3]. A three-point transform instead wraps the last value into slot zero and gives [−1,−1,2]. For long streams, process padded blocks and combine or discard overlap as appropriate, instead of requiring one transform over the entire stream.

## 3.9 Factor a two-dimensional DFT into row and column passes

A rectangular image uses a product Fourier basis. The kernel factors into a horizontal and vertical complex exponential, so transform rows then columns, or reverse the order. A stripe constant along one direction has only the zero frequency index in that direction. DFT multiplication also wraps image edges unless you zero-pad to at least the output size along both axes, or intentionally use periodic boundaries.

## Summary

Match transform normalization and system boundaries to the task. In particular, pointwise products of DFTs produce circular convolution; padding converts it to a full linear result only when all resulting indices fit.

## Original practice

1. **An eight-sample real vector has X[1]=3+2j. What is X[7]?** It is 3−2j by conjugate symmetry.
2. **A 9×12 image is convolved with a 4×2 kernel. What is the smallest transform grid for full linear convolution?** At least 12×13. Padding just one axis still lets energy wrap along the other.
