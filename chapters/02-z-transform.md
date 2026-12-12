# 2. Use complex radius as well as frequency

## 2.0 Keep growth and support in the transform model

The DTFT evaluates on the unit circle. The z-transform also varies radius, allowing the same complex exponential basis to test exponentially weighted sequences. When a DTFT does not converge outright, a z-transform can still be useful on another annulus.

## 2.1 Treat the formula and its region of convergence as a pair

The bilateral transform is `X(z)=Σ_n x[n]z^{−n}`. With x[n]=aⁿu[n] and a≠0, the series sums to `1/(1−az⁻¹)` for `|z|>|a|`. The same rational expression represents `−aⁿu[−n−1]` for `|z|<|a|`. Recording just the algebra loses which side in time the sequence occupies. A pole lies outside the region of convergence, not in it.

## 2.2 Invert from the annulus, not just pole locations

Expand factors as a power series compatible with the indicated radius. For `2/(1−0.25z⁻¹)`, an outside region yields [2,0.5,0.125,…] starting at n=0. With the inside region it instead describes negative-time terms, beginning with −8 at index −1. Partial fractions split a rational transform into terms whose inverse can be read from known pairs; use a Laurent expansion or contour method when the split is inconvenient.

## 2.3 Translate time operations into algebra with conditions

A delay of d samples multiplies by z⁻ᵈ. Convolution multiplies transforms wherever both relevant sums converge absolutely. The common region is sufficient except for possible new issues at zero or infinity from monomial shifts; cancellations can enlarge the actual region. For example, multiplying `1/(1−az⁻¹)` on its exterior by `1−az⁻¹` yields δ[n], whose transform no longer has a pole at a.

## 2.4 Classify filters using poles, zeros and support

Under initial rest, an LSI difference equation has transfer function `H(z)=B(z)/A(z)`. A one-pole causal filter with pole at 0.8 is BIBO stable because its exterior region contains the unit circle. A causal pole at 1.2 gives an unstable impulse response; the corresponding anticausal realization has an interior region containing the unit circle. Algebraic pole cancellation gives the input–output relation, but can hide an internal unstable mode in a particular implementation.

## 2.5 Generalize to spatial transforms

For indexed images, `X(z₁,z₂)=Σ_m Σ_n x[m,n]z₁^{−m}z₂^{−n}`. A separable kernel factors; for a horizontal first difference and vertical two-tap mean the response is `(1−z₁⁻¹)(1+z₂⁻¹)/2`. It rejects images constant along the first axis, irrespective of the second. Two-dimensional support can be more complicated than a product of annuli, so do not reuse the one-dimensional ROC rule indiscriminately.

## Summary

A rational form, an ROC and an initial-condition convention are distinct pieces of information. Restrict to the unit circle only if it is included.

## Original practice

1. **Two causal real filters have poles 0.9 and −0.9 respectively. Which makes an oscillatory impulse response?** The negative pole leads to a sign flip each sample.
2. **Can an impulse response with nonzero past and future be stable?** Yes. Both sides may decay fast enough, making the unit circle lie within the resulting annulus.
