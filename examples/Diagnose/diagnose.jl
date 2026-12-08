# Funnel (Neal): a centered parameterization that samples badly, and the
# non-centered one that fixes it. Compare divergences, ESS and R̂.
#
# v10's diagnose(sm) ran CmdStan's `bin/diagnose` utility; here the same
# signals come from the sampler columns and stan_summary.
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
function report(fit)
    nt = namedtuple(fit)
    s = DataFrame(stan_summary(fit))
    row = s[s.name .== "y", [:name, :Mean, :ESS_bulk, :R_hat]]
    row |> display
    (divergent = sum(nt.divergent__), ess = row.ESS_bulk[1])
end

fit1 = stan(StanModel("diagnose_1", diagnose_1); num_chains = 4, seed = 1)
r1 = report(fit1)
fit2 = stan(StanModel("diagnose_2", diagnose_2); num_chains = 4, seed = 1)
r2 = report(fit2)
(centered = r1, noncentered = r2) |> display

# The centered funnel mixes badly: far lower ESS for y, and usually divergences.
@test r2.ess > 5 * r1.ess
@test r2.divergent <= r1.divergent
