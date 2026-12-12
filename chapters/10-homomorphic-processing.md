# 10. Separate components that do not add

An echo is added in a waveform model, but the path from a dry signal to the resulting waveform is a convolution. Illumination often scales the light reflected by an object. In each case, identify the operation that actually combines the components before choosing a domain in which to separate them.

## 10.0 When an additive model is the wrong starting point

Ordinary filtering is powerful when components add and occupy different frequency bands. It does not make two unknown convolution factors identifiable just because they are separable in principle. Homomorphic processing chooses coordinates in which the given product or convolution turns into ordinary addition. It then exploits a further assumption about where the components lie in those coordinates. Keep these two steps separate: the transformation supplies addition; the model supplies separation.

## 10.1 Translate the operation before invoking superposition

If a map \(D\) converts an input combination \(x\circ y\) to \(D(x)+D(y)\), then \(D^{-1} L D\), with \(L\) linear, can preserve the combination rule on a domain where both characteristic maps are admissible. It generally does not preserve ordinary addition on raw samples. An inverse, an identity, and a branch convention cannot be assumed for every possible input: zeros rule out a finite logarithmic coordinate, for example.

**Worked check.** On positive scalars let \(D=\log\) and \(L(v)=v/2\). The raw system is the square-root map. It respects multiplication, since \(\sqrt{4\cdot9}=\sqrt4\sqrt9=6\), but is not additive, since \(\sqrt{4+9}\ne\sqrt4+\sqrt9\).

## 10.2 Take logs of positive products

If \(x[n]=a[n]b[n]\) with both factors positive, then \(\log x[n]=\log a[n]+\log b[n]\) point by point. If \(a\) varies slowly and \(b\) quickly, smoothing or subtracting a local baseline in log coordinates can expose \(b\). Averaging logs corresponds to a geometric mean after exponentiation: it is appropriate for ratios and gains, not for a direct additive offset.

For two samples 9 and 16, their geometric-mean baseline is 12, and dividing each by 12 gives \(3/4\) and \(4/3\): their product is one. Explicitly decide how to handle dark pixels and zeros. Clipping to a floor makes the computation finite but changes its interpretation below that floor.

## 10.3 Correct uneven lighting without erasing the subject

A simple image model is intensity = illumination × reflectance. On positive, linear-light measurements, use a smoothly varying estimate of log illumination; subtract it from log intensity and optionally add a reference brightness before exponentiating. This can make locally comparable features easier to see under a broad lighting gradient. It is not a general inverse for natural images: cast-shadow edges and object texture overlap in spatial frequency, bright areas may clip, and display gamma distorts the physical model.

For a row with reflectances \([0.5,1,0.5,1]\) under calibrated illuminations \([1,1,2,2]\), observed intensities are \([0.5,1,1,2]\). Dividing by the known field recovers reflectances. Estimating that field from the four pixels alone is ambiguous: intensity 1 is both a bright patch in the dim half and a dark patch in the brighter half.

## 10.4 Turn a convolution into a sum in cepstral coordinates

For \(y=x*h\), the z-domain product \(Y=XH\) admits \(\log Y=\log X+\log H\) only on compatible branches and an appropriate common region. The **complex cepstrum** is the inverse transform of the complex log spectrum: use log magnitude and consistently unwrapped phase, not log magnitude alone. Sample index in the cepstral domain is often called *quefrency*. It describes the variation of a log spectrum, not ordinary frequency.

**Worked echo model.** Let \(h[n]=\delta[n]+0.4\delta[n-6]\). On the unit circle, expanding \(\log(1+0.4z^{-6})\) shows nonzero positive-quefrency terms at multiples of 6: \(0.4\) at 6, \(-0.08\) at 12, \(0.4^3/3\) at 18. A known isolated echo can therefore give a detectable cepstral pattern. Removing only the first peak is not exact inversion; the log represents the whole series.

## 10.5 Use support and phase information to characterize the cepstrum

For rational responses with no unit-circle zeros or poles, write factors in convergent log-series forms on each side of the unit circle. A zero \(1-az^{-1}\) with \(|a|<1\) contributes \(-a^k/k\) at positive indices \(k\); a pole with the same factor in the denominator reverses those signs. An exterior root gives a negative-index contribution after separating gain and delay. A pure delay has linear phase and unit magnitude; it cannot be recovered from a magnitude-only cepstrum.

For real signals and compatible phase conventions, taking the real log magnitude corresponds to retaining the even part of the complex cepstrum after treating any delay separately. It therefore discards distinctions between factors with the same magnitude. For example, reflecting a real interior zero through the unit circle and adjusting overall gain can preserve magnitude, but not the complex cepstrum.

## 10.6 Make the characteristic transform computable

One finite-block implementation computes a DFT, unwraps phase, separates any integer-delay trend or winding, forms \(\log|X[k]|+j\phi[k]\), and takes the inverse DFT. Reverse the steps by restoring the phase trend, exponentiating the modeled log spectrum, and transforming back. Keep the selected convention with the stored coefficients: a one-sample shift can ruin reconstruction even if the reconstructed magnitude is right.

Frequency samples produce a periodic cepstral sequence. Increase transform length and compare the low-quefrency coefficients and reconstruction residual; padding helps resolve periodic wraparound but cannot repair a true unit-circle zero or unreliable phase near a notch. A magnitude floor is a regularization choice. If phase is not needed, the magnitude-only variant is easier, but it is not an equivalent inverse system.

## 10.7 Deblur or separate a source only when the factors leave different signatures

An echo can have peaks at predictable delays; a broad spectral envelope often occupies lower quefrencies than fine periodic spectral structure. A gate or weighted window on cepstral coefficients, called a *lifter*, can separate these when their support is sufficiently distinct. In speech-like mixtures, use the envelope to summarize smooth resonances; do not assume it perfectly recovers the filter independently of the source. In deconvolution, first check whether the forward path can be measured or calibrated; explicit inversion with regularization may be easier to validate than blind factorization.

Compare a cleaned signal against a held-out synthetic example in which the delay and gain are known, and inspect residual echoes or envelope distortion. A pleasant-sounding output is not evidence of unique recovery.

## Summary

Identify the combination law, state which characteristic transform is invertible on your input class, specify the separation assumption, and check the inverse. Mixing up these steps turns a model-specific tool into a promise it cannot keep.

## Original practice

1. **Question:** If adding 4 counts to every pixel produces a dark-current offset, should you remove it with a log-domain illumination correction? **Answer:** Remove or calibrate the additive offset in the linear-light domain first. The log does not map an additive offset to a separable additive component.
2. **Question:** For the echo \(h[n]=\delta[n]+0.2\delta[n-9]\), calculate the first two nonconstant log coefficients. **Answer:** \(0.2\) at index 9 and \(-0.02\) at index 18. The separation between them follows the echo delay.
3. **Question:** Can the real cepstrum tell you whether a system is delayed by five samples? **Answer:** No. A pure delay leaves magnitude unchanged.
