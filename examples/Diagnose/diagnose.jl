# Funnel (Neal): a centered parameterization that samples badly, and the
# non-centered one that fixes it.
#
# sampler_diagnostics makes the checks of CmdStan's `bin/diagnose` (v10's
# diagnose(sm)) and returns them as values; print = true shows its report.
using CmdstanJ, DataFrames, Statistics, Test

diagnose_1 = "
parameters {
  real y;
  vector[9] x;
}
model {
  y ~ normal(0, 3);
  x ~ normal(0, exp(y/2));
}
"
diagnose_2 = "
parameters {
  real y_raw;
  vector[9] x_raw;
}
transformed parameters {
  real y;
  vector[9] x;
  y = 3.0 * y_raw;
  x = exp(y/2) * x_raw;
}
model {
  y_raw ~ std_normal(); // implies y ~ normal(0, 3)
  x_raw ~ std_normal(); // implies x ~ normal(0, exp(y/2))
}
"
fit1 = stan(StanModel("diagnose_1", diagnose_1); num_chains = 4, seed = 1)
d1 = sampler_diagnostics(fit1; print = true)
d1 |> display

fit2 = stan(StanModel("diagnose_2", diagnose_2); num_chains = 4, seed = 1)
d2 = sampler_diagnostics(fit2; print = true)
d2 |> display

# ESS of y in both, from stansummary
ess(fit) = (s = DataFrame(stan_summary(fit)); s[s.name .== "y", :ESS_bulk][1])
(centered = ess(fit1), noncentered = ess(fit2)) |> display

@test !d1.ok
@test "y" in d1.high_rhat
@test d2.ok
@test ess(fit2) > 5 * ess(fit1)
