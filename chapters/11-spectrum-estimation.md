# 11. Estimate power distribution from a finite record

For a wide-sense stationary process, the power spectral density (PSD) is the transform of its autocovariance when the mean has been removed. A measured block contains only one realization and finitely many lags. This chapter distinguishes an estimator’s randomness from its systematic error and puts both in units you can interpret.

## 11.0 Ask whether a PSD is the right object

A single transient, such as a tap test, may call for an energy spectrum or time-frequency picture rather than a stationary PSD. A steady motor vibration record can support a PSD model, provided its speed and load stay sufficiently stable. A finite record plotted with an FFT does not itself establish stationarity. Remove a deterministic mean if the aim is fluctuating power; if a DC component is meaningful, report it separately rather than silently deleting it.

## 11.1 Separate bias, variance, and consistency

For an estimator \(\hat\theta\) of a real parameter \(\theta\), squared-error risk decomposes as \(\operatorname{MSE}=\operatorname{Var}(\hat\theta)+(E[\hat\theta]-\theta)^2\). Bias quantifies a systematic shift under repeated experiments, not the error on a specific record. Consistency asks whether the estimator converges in probability as observations increase. Low bias is not enough if uncertainty stays large.

**Worked comparison.** Two candidate estimators have (bias, variance) \((0,0.20)\) and \((0.2,0.05)\). Their MSEs are 0.20 and 0.09. The biased estimator wins for this squared-error comparison. If the goal is accurate peak frequency rather than pointwise amplitudes, evaluate that feature’s error directly.

## 11.2 Choose a lag normalization knowingly

For a length-\(N\) record with known mean zero, at nonnegative lag \(m<N\) sum \(x[n+m]x[n]^*\) for \(n=0,\ldots,N-m-1\). Dividing by \(N\) multiplies expected true covariance by \(1-m/N\); dividing by \(N-m\) removes that factor under stationarity. For complex data use conjugate symmetry for negative lags. Sample-mean subtraction adds estimation effects, so the overlap normalization is not generally exactly unbiased when the mean is estimated.

**Worked comparison.** For \([2,-1,1]\), the lag-1 sum is \(-3\), so the two divisions give \(-1\) and \(-1.5\). At lag 2 only one product contributes. The \(1/N\) covariance estimate has a nonnegative transform; the overlap-normalized estimate need not. For \([1,-1]\) the overlap-normalized estimate has center lag 1 and neighboring lags \(-1\), making the transformed estimate at DC equal to \(-1\), which cannot represent physical power.

## 11.3 The raw periodogram is a baseline, not a precision guarantee

For a rectangular data block use \(I_N(\omega)=|\sum_{n=0}^{N-1}x[n]e^{-j\omega n}|^2/N\) in the discrete-time angular-frequency convention. It equals the transform of the \(1/N\) covariance estimate. Its expectation is the true PSD smoothed by a nonnegative spectral kernel: peaks spread and neighboring tones can contaminate each other. Increasing \(N\) narrows the main lobe. Under common nondeterministic conditions, however, pointwise variance does not go to zero without smoothing.

**Worked check.** A four-sample real record \([1,-1,1,-1]\) has periodogram value 4 at \(\omega=\pi\) and zero at the other three DFT bins. Averaging the four bins yields mean square 1, not 4. A non-bin-centered tone spreads beyond one bin; the height of the largest bin alone is not a reliable measure of its power.

## 11.4 Reduce random variation by sacrificing resolution

Two practical routes are to smooth adjacent frequency estimates or to average periodograms across blocks. Lag-window estimates instead suppress large-lag entries and then transform; their frequency-domain counterparts smooth, with a kernel determined by the lag window. A taper on each block lowers some sidelobes but typically broadens the main lobe. Choose the estimator from the measurement objective: weak tones beside a strong line, separation of close tones, and a stable broadband estimate favor different tradeoffs.

Eight independent block spectra of the same variance give an average variance one eighth as large; overlapping blocks are correlated and cannot be counted as eight independent observations. Shortening the block to get more averages also blurs close lines. Record window, block length, overlap and normalization if another engineer must reproduce the plot.

## 11.5 Cross statistics compare two channels, not just their strengths

With a stated convention, estimate \(R_{xy}[m]=E[x[n+m]y[n]^*]\) after subtracting their means, and transform it to obtain \(S_{xy}\). For an unsmoothed paired block this convention gives \(X Y^*/N\). The spectrum is generally complex; its phase distinguishes relative timing, provided channel alignment and conjugation order are known.

If \(y[n]=x[n-d]\) with no added noise, \(S_{xy}=S_{xx}e^{+j\omega d}\) in this convention. Swapping channels flips the phase sign. For a noisy pair, average the complex cross products before normalizing to estimate magnitude-squared coherence; a single nonzero bin of a one-block calculation gives magnitude-squared coherence one even for unrelated channels. That value is an algebraic cancellation, not proof of a relationship.

## 11.6 Use the FFT without confusing grid spacing and resolving power

The FFT changes computation cost, not the estimator. Compute a tapered block FFT; normalize its squared magnitude by window energy for a discrete-time, two-sided PSD, and also divide by sampling rate for density per Hz. For real data, double only the interior positive-frequency bins when converting to a one-sided density; DC and Nyquist, if present, have no distinct partners. To form a **linear** autocorrelation through an FFT, pad to at least \(2N-1\) before forming the squared magnitude and arrange lag indices after inversion. Otherwise it is circular.

Padding to 8192 points on a 256-sample block gives densely spaced samples of the same spectral estimate. It cannot create information equivalent to observing an 8192-sample block.

## 11.7 Diagnose a plausible spectral result before reporting it

Suppose an accelerometer sampled at 4096 Hz contains two persistent tones near 450 and 458 Hz, plus a broadband floor. A 256-sample block has 16 Hz bin spacing; a tapered main lobe is wider than the separation, even if padding yields finely spaced display bins. Try a 2048-sample block (2 Hz grid spacing), inspect the chosen taper’s main lobe and unequal-tone masking, and use multiple blocks from the same operating regime. If speed drifts during a long block, the peaks can broaden for a physical reason; segment by stable runs before changing estimators.

Check that one-sided density integrated over frequency gives the expected power under its window weighting. Report the frequency axis, units, preprocessing, effective averaging, and whether a small feature survives changes in reasonable settings. A line that vanishes when only the taper changes may be leakage rather than another oscillator.

## Summary

Raw periodograms resolve more detail as records grow but remain noisy pointwise. Smoothing exchanges detail for lower variance. Correct units, lag conventions, and validation against a known fixture matter as much as choosing an FFT.

## Original practice

1. **Question:** You retain 500 short samples and pad to 16,000. Did the effective observation time increase? **Answer:** No. The spectrum is evaluated on a denser grid, and its main lobe is still set by the 500 observed samples and the taper.
2. **Question:** What goes wrong if all positive bins in a real, even-length one-sided FFT are doubled, including Nyquist? **Answer:** Nyquist is its own negative-frequency partner and would be counted twice. The same warning holds for DC.
3. **Question:** Why can a stationary input with a flat PSD produce an irregular one-block plot? **Answer:** The sample spectrum is random. A flat PSD describes an ensemble property, not equality of powers on a single realization.
