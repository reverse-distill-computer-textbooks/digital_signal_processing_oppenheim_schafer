# Introduction: processing waveforms as data

A digital signal processor acts on numerical samples. In a sampled microphone path, the analog front end limits the bandwidth, the converter samples and quantizes, the program changes the sequence, and an optional output converter reconstructs an analog waveform. Sampling sets the available time grid; quantization sets the available value grid. They cause different errors, so raising the sample rate does not by itself eliminate coarse amplitude steps.

**Why digitize?** The same arithmetic can implement many precisely repeatable responses; parameters can be changed in software and results can be stored or transmitted. **When does it help?** When the bandwidth, arithmetic precision, latency and energy budgets fit the implementation. A numerical model can be right while its digital realization misses a deadline or overflows.

**Original example.** A 1 kHz sensor sampled at 8 kHz can use the two-tap average `y[n] = (x[n] + x[n−1])/2`. This removes a component that alternates sign every sample, but passes a constant. It cannot remove a high analog tone that already aliased onto the desired band. Put antialiasing before sampling and numerical smoothing after.

**Review.** Are continuous-valued samples automatically digital? Not necessarily. A discrete-time mathematical sequence may have continuous-valued entries; digital storage imposes a finite representation.
