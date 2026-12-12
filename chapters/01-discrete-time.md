# 1. Describe sequences and the systems that act on them

## 1.0 Choose the sequence model

A sampled waveform is indexed by integers, but a sequence need not come from a physical waveform: transaction counts and spatial pixels also fit. First identify the index origin, units and sample interval. Shifting an array in memory is not the same as changing the sampling clock.

## 1.1 Build signals from indexed weights

The unit sample δ[n] is one at n=0 and zero elsewhere. The step u[n] is one at n≥0. Every sequence can be written as a sum of shifted unit samples weighted by x[k]. For example, a vector with nonzero entries −2 at index −1 and 5 at index 2 is `−2δ[n+1]+5δ[n−2]`. Use explicit index labels when a signal has negative support; a bare array does not encode them.

## 1.2 Infer the output from impulse responses

Linearity lets you sum responses to weighted input components. Shift invariance means the response to δ[n−k] is h[n−k], where h is the response to δ[n]. Together these give `y[n] = Σ_k x[k]h[n−k]`. With samples [2, 3] beginning at index zero and h=[1,−1], the output is [2,1,−3], including the final tail after the input ends. This transform models a first difference; it rejects a constant after the boundary transient.

## 1.3 Separate implementability from boundedness

An LSI system is causal exactly when h[n]=0 at negative n: present outputs do not depend on future inputs. It is BIBO stable exactly when `Σ_n |h[n]|<∞`, since this sum bounds the output peak for bounded inputs. The accumulator h[n]=u[n] is causal but unstable; a unit-step input gives n+1 for n≥0. A finite idealized advance is stable but noncausal; an offline pass can implement it, while a live system needs added delay or prediction.

## 1.4 Turn an equation into a running update

A constant-coefficient difference equation combines delayed outputs and inputs. With initial rest and `y[n]=x[n]+0.7y[n−1]`, a unit sample gives `h[n]=0.7ⁿu[n]` and absolutely summed magnitude 1/(1−0.7). Explicitly distinguish this zero-state transfer from the response to a stored nonzero previous output. The same recurrence can start with a transient that the convolution with future inputs alone does not capture.

## 1.5 Recognize the modes that keep their shape

For LSI systems with a convergent frequency response, a complex sinusoid `e^{jωn}` is scaled by `H(e^{jω})=Σ_n h[n]e^{−jωn}`. Frequency repeats modulo 2π because n is integer. If `h=[1,1]/2`, then `H(0)=1` and `H(π)=0`: the average passes a constant and nulls alternating samples. Use sinusoidal response to reason about bands, but distinguish true steady-state behavior from finite starts.

## 1.6 Exploit symmetry without inventing information

A real sequence has conjugate symmetry: `X(−ω)=X(ω)*`. Its real part is even, imaginary part odd, and magnitude even. If the sequence is also even about index zero, its transform is real; a delay from that origin adds a complex phase. A length-three symmetric FIR centered at index one need not have a real transform, but removing its linear delay leaves a real amplitude.

## 1.7 Connect sampling rate to what can be recovered

Sampling at interval T makes frequencies separated by `1/T` Hz give the same complex sequence. At 10 kHz, 2 kHz and 12 kHz tones are indistinguishable from samples alone. If the input is strictly bandlimited below half the sample rate, ideal spectral replicas do not overlap; real filters need room to roll off. Antialiasing cannot be postponed until after overlap.

## 1.8 Extend the model to two independent indices

A two-dimensional convolution uses horizontal and vertical shifts: `y[m,n]=Σ_a Σ_b h[a,b]x[m−a,n−b]`. If h is a product of one row kernel and one column kernel, convolution factors into two one-dimensional passes. A 5×5 separable blur can then use roughly 10 rather than 25 tap operations per interior pixel. Border extension belongs to the model; reflect, zero-pad and wrap give different edge results.

## Summary

Indexing and support come first. Then test linearity and shift invariance, obtain h, and choose the time domain or frequency domain based on the question.

## Original practice

1. **What is the step response of h=[1,−2,1]?** Beginning at n=0 it is [1,−1,0,0,…]; each term is a prefix sum.
2. **Why does h[n]=δ[n+3] fail the live causality test?** Its output is x[n+3]. Three samples of lookahead are required unless three samples of latency are accepted.
