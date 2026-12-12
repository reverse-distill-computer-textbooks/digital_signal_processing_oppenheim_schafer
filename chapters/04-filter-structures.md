# 4. Turn a filter equation into a realizable network

Knowing the input-output transfer function tells you what to implement, but not how to lay out its delays, time its multiplies, or represent its internal states. This chapter treats those choices as part of the engineering problem.

## 4.0 Decide what “equivalent” must mean

Start with a zero-state transfer function and an explicit convention that a delay is `z⁻¹`. Two networks with the same transfer function agree for zero initial state and exact arithmetic; they need not have the same finite-word error, initial-state response, or critical path. If the intended use is a bit-exact reference, record the internal rounding and reset assumptions too.

## 4.1 Use a graph to expose dependencies

Draw an edge for each contribution to a node. Gains multiply along a single path; contributions from parallel paths add. Mark delays separately: every physical feedback loop needs enough delays or must be eliminated analytically, otherwise it may describe an algebraic loop rather than a clocked update. For `y[n]=x[n]+0.25y[n−1]`, the recirculating edge gain is `0.25z⁻¹`, so summing the geometric path series yields `H(z)=1/(1−0.25z⁻¹)`. For implementation, that same edge tells you which old value must be read before state is overwritten.

## 4.2 Separate state from instantaneous wiring

A state form `s[n+1]=A s[n]+B x[n]`, `y[n]=C s[n]+D x[n]` makes delay contents explicit. With zero initial state, `H(z)=D+C(zI−A)⁻¹B`. For the recursion above take `s[n]=y[n−1]`, giving `A=C=0.25`, `B=D=1`. Use this form for analyzing internal range or applying a change of basis. State coordinates can be scaled without changing the exact transfer, but their peaks after scaling matter to hardware.

## 4.3 Pick a structure for a recursive filter

A difference equation can be implemented by separate input/output histories (direct form I), or by sharing delays via a common internal sequence (direct form II). Cascading low-order sections breaks a large polynomial into manageable pieces; parallel branches can instead expose separate modes. Do not select by register count alone. For `H(z)=(1−0.9z⁻¹)/(1−0.95z⁻¹)`, the zero-state DC gain is 2, while the direct-form-II denominator stage alone has DC gain 20. That internal headroom difference matters even when both graphs are right on paper.

## 4.4 Reverse signal paths without changing the transfer

For a single-input single-output linear signal-flow graph, reverse every branch and exchange input and output, assigning summation to merge points and duplication to splits as needed. Each forward path has a corresponding reversed path with the same scalar product. For `H(z)=2+3z⁻¹`, one transposed realization forms `y[n]=2x[n]+s[n]`, `s[n+1]=3x[n]`. Transposition is useful when moving long summation paths across registers or changing the direction of fanout. It is not time reversal of the input, and moving quantizers requires fresh numerical tests.

## 4.5 Exploit finite impulse length and coefficient symmetry

An FIR filter can use a tapped delay line, an equivalent transposed graph, or cascaded shorter sections. A symmetric FIR lets paired samples share a multiplier: `h=[2,−1,4,−1,2]` gives `2(x[n]+x[n−4])−(x[n−1]+x[n−3])+4x[n−2]`. The two edge pairs reduce five multiplications to three weighted terms, but their sums may need an extra bit. If you quantize each member of a pair independently, verify that their intended equality survives; otherwise exact linear phase can be lost.

## 4.6 Follow coefficient errors through the realized form

Quantizing coefficients changes zeros and poles rather than merely adding output noise. Especially for close or repeated roots, small coefficient changes can make larger relative changes in decay times and resonant frequencies. An intended pole at `31/32` rounds to 1 on an eighth-step grid that includes 1. The implemented causal pole is then marginal, not strictly stable. Compare the quantized section transfer, intermediate ranges and zero-input behavior. A cascade of sections is useful because you can inspect poles and scale each state locally, not because it makes error disappear.

## 4.7 Use a second graph to reason about sensitivity

Tellegen-style reasoning pairs an original network with a companion on the same branch incidence structure. Node conservation in one network and branch differences of node potentials in the other make certain whole-network sums cancel. The digital-filter payoff is a systematic way to relate a branch change to its externally visible effect, often by evaluating a forward signal and a reverse response. For an uncomplicated two-stage cascade `H=G₂G₁`, a small change in a coefficient of `G₁` reaches the output through `G₂`; a companion graph generalizes this idea when there are many paths or recirculating gains. It is a local sensitivity calculation, not a guarantee for large rounding steps or clipping.

## Review

- **Question:** Which implementation properties does the transfer function alone settle? **Answer:** The exact zero-state input-output relation, not the internal word lengths, initialized response, or physical timing.
- **Try it:** Write the transposed accumulator form of `h=[1,−2,1]`, then put rounding after each accumulation. Compare it with a rounded-output-only direct form. Distinct results need not indicate a wrong exact-arithmetic graph.
