# 8. Describe signals by their statistics

## 8.0 Choose a model when a single trace is not enough

A stable oscillator may be modeled as a waveform, but its measurement noise is better characterized by variance and spectral shape than by predicting the next exact sample. This chapter tracks properties of the generating process; Chapter 11 addresses their estimation from finite records.

## 8.1 Distinguish the process from one realization

A process is a family X[n] indexed by time; choosing one outcome yields a full trajectory. Wide-sense stationarity (WSS) requires finite second moments, a time-independent mean and correlation depending only on lag. It does not require independent samples or normal distributions. A random phase Φ uniform on [0,2π) makes X[n]=2 cos(ω₀n+Φ) mean zero with correlation 2 cos(ω₀k); each realization is a coherent sinusoid rather than freshly generated noise at every n. Specify whether vector distributions or only second moments need to be stationary.

## 8.2 Separate ensemble and time averaging

Use Rₓ[k]=E[X[n+k]X*[n]] for correlation and Cₓ[k]=Rₓ[k]−|μ|² for covariance of WSS data. The first includes any constant offset; the second measures fluctuations around the mean. An ensemble mean averages across outcomes, while a time average uses one outcome repeatedly. WSS alone does not let a time average replace an ensemble average. For X[n]=B at every n, with B equally likely −1 or +1, the ensemble mean is zero but every observed time average stays equal to B. Check the relevant form of ergodicity or use multiple independent runs if correlation extends across the record.

## 8.3 Replace total energy by power per sample

A persistent stationary noise record usually has infinite total energy. Its power spectrum is the DTFT of the correlation (or its spectral-measure equivalent when there are discrete lines). In the absolutely summable case Sₓ(ω)=Σ Rₓ[k] exp(−jωk); the average power Rₓ[0] is the integral over one period divided by 2π. A nonzero mean gives a spectral line at DC if you transform correlation rather than covariance. Zero-mean white noise with variance 4 has Sₓ(ω)=4 even though a single periodogram looks irregular. Use physical units consistently: power density per rad/sample is not the same convention as density per hertz.

## 8.4 Compute how a filter reshapes power

For a WSS input and an absolutely summable deterministic LTI impulse response, the output is WSS, with mean μ times Σh[n] and spectrum |H(ω)|²Sₓ(ω). For unit-variance white input and h=[1/2,1/2], the output variance is 1/2 and lag-one covariance is 1/4, because consecutive outputs use one common input. Its spectrum is (1+cos ω)/2. White input has become colored output even though total power dropped. Use this multiplication when evaluating an anti-noise filter; it does not apply unchanged when coefficients depend on the measured noise.

## Summary

Stationarity says certain statistics are invariant in time; it is not a promise about what one long recording will reveal. Power spectra describe second moments, and linear filters operate on them by magnitude squared.

## Original practice

1. **Question:** For the two-tap average above, what is covariance at lag 2? **Answer:** Zero for white input: the two averages no longer share any input samples, so every cross term has zero covariance.
2. **Question:** Will adding 3 to every noise sample change its covariance spectrum? **Answer:** No. It changes the mean and adds a DC line to the correlation spectrum.
