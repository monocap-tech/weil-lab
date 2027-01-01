import WeilDefect.RHResumption.PrimeEndpoint
import WeilDefect.RHResumption.FactorialQuotient
import WeilDefect.RHResumption.CRTCovariance

/-! Axiom audit for RH resumption pass R1 (RH-CLAUDE-06). Expected: propext, Classical.choice, Quot.sound only. -/

#print axioms WeilDefect.RHResumption.PrimeEndpoint.sum_primes_gap
#print axioms WeilDefect.RHResumption.PrimeEndpoint.sum_primes_top
#print axioms WeilDefect.RHResumption.PrimeEndpoint.floor_mem
#print axioms WeilDefect.RHResumption.PrimeEndpoint.D_gap
#print axioms WeilDefect.RHResumption.PrimeEndpoint.theta_gap
#print axioms WeilDefect.RHResumption.PrimeEndpoint.Jθ_eq_on_gap
#print axioms WeilDefect.RHResumption.PrimeEndpoint.profile_concave
#print axioms WeilDefect.RHResumption.PrimeEndpoint.Jθ_ge_min
#print axioms WeilDefect.RHResumption.PrimeEndpoint.D_top
#print axioms WeilDefect.RHResumption.PrimeEndpoint.theta_top
#print axioms WeilDefect.RHResumption.PrimeEndpoint.Jθ_jump
#print axioms WeilDefect.RHResumption.PrimeEndpoint.jump_pos
#print axioms WeilDefect.RHResumption.PrimeEndpoint.exists_succ_around
#print axioms WeilDefect.RHResumption.PrimeEndpoint.Jθ_prime_nonneg
#print axioms WeilDefect.RHResumption.PrimeEndpoint.Jθ_nonneg_of_leftLim
#print axioms WeilDefect.RHResumption.FactorialQuotient.Icc_one_eq_Ioc
#print axioms WeilDefect.RHResumption.FactorialQuotient.psi_natCast
#print axioms WeilDefect.RHResumption.FactorialQuotient.Q_natCast
#print axioms WeilDefect.RHResumption.FactorialQuotient.log_factorial_vonMangoldt
#print axioms WeilDefect.RHResumption.FactorialQuotient.G_factorial
#print axioms WeilDefect.RHResumption.FactorialQuotient.high_block_floor
#print axioms WeilDefect.RHResumption.FactorialQuotient.T_decomp
#print axioms WeilDefect.RHResumption.CRTCovariance.sum_range_id_q
#print axioms WeilDefect.RHResumption.CRTCovariance.sum_range_sq_q
#print axioms WeilDefect.RHResumption.CRTCovariance.f_lt
#print axioms WeilDefect.RHResumption.CRTCovariance.sum_f
#print axioms WeilDefect.RHResumption.CRTCovariance.sum_mul_f
#print axioms WeilDefect.RHResumption.CRTCovariance.f_add_mul
#print axioms WeilDefect.RHResumption.CRTCovariance.sum_blocks
#print axioms WeilDefect.RHResumption.CRTCovariance.cov_dvd
#print axioms WeilDefect.RHResumption.CRTCovariance.sum_mod_perm
#print axioms WeilDefect.RHResumption.CRTCovariance.cov_coprime
