# 5. Choose a digital filter that meets a specification

The design problem starts with tolerances, not an algorithm name. State frequencies in units you can convert unambiguously, and write down ripple, attenuation, phase or delay, arithmetic budget, and sample rate before choosing IIR or FIR.

## 5.0 Translate a purpose into constraints

An anti-alias filter and a waveform-preserving equalizer may have similar magnitude requirements but different phase and latency budgets. Distinguish the passband edge from the stopband edge; demanding an abrupt jump at a single frequency defines a limiting ideal, not a practical short filter. Use a transition interval to make an accuracy-and-cost trade possible.

## 5.1 Map an analog design into a recursive digital filter

The bilinear map substitutes `s=(2/T)(1−z⁻¹)/(1+z⁻¹)`. It sends the stable left half-plane inside the unit circle and maps the imaginary axis once onto the digital unit circle, but it warps frequencies by `Ω=(2/T)tan(ω/2)`. Use prewarping when a digital edge must land at a specified `ω`. Impulse invariance instead samples a scaled analog impulse response, sending poles `p` to `exp(pT)`. It preserves sampled decay modes but folds analog spectrum replicas together, so it is attractive only when the analog content near and above Nyquist is sufficiently small for the application.

## 5.2 Calculate the mapping before comparing designs

Set `T=1` and choose a one-pole analog low-pass `Hₐ(s)=2/(s+2)`. The bilinear substitution gives `H(z)=(1+z⁻¹)/2`: unity at DC, zero at Nyquist, and magnitude `1/√2` at `ω=π/2`. The analog cutoff of 2 maps to that digital edge exactly; treating the two frequency numbers as identical would miss it. Applying sampled exponential coefficients instead yields a pole at `e⁻²`; after normalizing DC gain that design still has no Nyquist zero. The difference is a consequence of the mapping, not an error to calibrate away.

## 5.3 Optimize a recursive design directly when prototypes do not fit

For unusual gain shapes or joint magnitude/phase goals, define a frequency-domain objective for digital coefficients and impose pole constraints. Exchange speed for reliability consciously: recursive optimization can be nonlinear, initial guesses matter, and a frequency grid is only a sample of a continuous specification. Recheck peaks on a finer grid and check realized stability after coefficient rounding. Use second-order sections with controlled pole radii when a global high-order denominator is poorly conditioned.

## 5.4 Make FIR symmetry serve the phase requirement

For real symmetric length-`L` coefficients, `H(e^{jω})=e^{-jω(L−1)/2}A(ω)` with real `A`. Away from spectral zeros, phase slope describes a constant delay of `(L−1)/2`; sign changes can add π jumps. Symmetric even-length coefficients force a zero at Nyquist, while antisymmetric filters force a zero at DC. Pick a symmetry class whose unavoidable zeros meet, rather than contradict, the target. FIR means a finite impulse response, not necessarily linear phase; that phase property requires suitable coefficients.

## 5.5 Shape a truncated ideal response with a window

A centered ideal low-pass has coefficients `sin(ωc m)/(πm)` at nonzero offset `m` and `ωc/π` at the center. Keep a finite span and multiply by a window, then shift indices to make the design causal. In frequency, the window smears the ideal edge. Stronger sidelobe suppression generally costs a wider transition at fixed length; increasing length and changing the window are different adjustments. Use windowing for a transparent first design, then measure achieved ripple instead of treating the nominal cutoff as an exact passband boundary.

## 5.6 Optimize a finite filter against the bands you care about

Frequency sampling, least squares, and minimax answer different questions. Sampling sets target values on a grid. Weighted least squares reduces aggregate error, while weighted minimax limits the largest weighted deviation. For a linear-phase FIR, remove the known phase factor and optimize the real amplitude. If maximum passband ripple is the binding requirement, a low integrated error is insufficient; inspect the peaks. In a minimax formulation, increasing a band's weight discourages ripple there at the expense of other bands unless you also raise order.

## 5.7 Compare final implementations, not just coefficient counts

IIR designs often meet steep magnitude changes using fewer coefficients, but pole placement, phase variation and quantized state behavior can dominate. FIR designs can give exact linear phase and have no feedback modes, often paying with more taps and greater group delay. Compare the two against the same band edges, worst errors, arithmetic widths and delay budget. Count memory traffic and multiplies per sample in the intended architecture: a longer symmetric FIR can exploit paired products and parallelize more readily than a long recursive chain.

## Review

- **Question:** You need exact linear phase and nonzero response at Nyquist. Can a real symmetric even-length FIR meet both? **Answer:** No; choose a compatible length/symmetry class or relax a condition.
- **Try it:** For a bilinear design with `T=1` and target digital edge `π/3`, calculate the analog edge `2tan(π/6)=2/√3`, then check the mapped response before and after coefficient rounding.
