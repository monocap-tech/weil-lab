# IV106 energy autocorrelation 01 — direct derivation
Status: derived, not native attached. Frozen a=11/10, L=8192*(11/3325).
For literal f supported in [-a,a], integrable and square integrable, put
A(t)=∫ conj(f(x)) f(x+t) dx. Cauchy-Schwarz gives boundedness and L2 translation continuity gives continuity. If |t|>2a, x and x+t cannot both lie in the support, so A(t)=0.
Fubini is justified by ∫∫ |f(x)||f(x+t)| dx dt = ||f||_1^2. Substituting y=x+t gives the ordinary Fourier transform of A as |F(ξ)|².
Periodize A on [−L/2,L/2] by B(t)=Σ_r A(t+rL). Compact support gives locally finite sums; B is continuous and L-periodic. The n-th coefficient is
(1/L)∫_{−L/2}^{L/2} B(t)e^{-2πint/L}dt = (1/L)∫_R A(s)e^{-2πins/L}ds = |F(n/L)|²/L.
Indeed the translates tile R up to null endpoints and the character is invariant under the integer translations.
The admitted M32 decay F(ξ)=O((1+|ξ|)^−1) makes these coefficients absolutely summable. The resulting Fourier series is uniformly convergent, and Fourier uniqueness in L² followed by continuity proves equality at every t, not merely a.e.
If 2a+|t|<L, all r≠0 images vanish by the reverse triangle inequality, so B(t)=A(t). At t=0 this yields exact sampled mass, and at t=±log n for the frozen seven-prime symbol (n≤9) it yields exact prime energy without image error.
The native support module targets the first and last geometry only. Continuity, Fubini, coefficient transport, Fourier uniqueness, and actual M32 attachment remain to be checked natively. No finite truncation or dual quadrature bound follows.
