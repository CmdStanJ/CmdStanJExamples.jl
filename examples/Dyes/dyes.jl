# Dyes (BUGS): matrix data, given as a Dict with Symbol keys and as a NamedTuple.
using CmdStanJ, MCMCChains, Statistics, Test

dyes = "
data {
  int BATCHES;
  int SAMPLES;
  matrix[BATCHES, SAMPLES] y;
}
parameters {
  real<lower=0> tau_between;
  real<lower=0> tau_within;
  real theta;
  array[BATCHES] real mu;
}
transformed parameters {
  real sigma_between;
  real sigma_within;
  sigma_between = 1/sqrt(tau_between);
  sigma_within = 1/sqrt(tau_within);
}
model {
  theta ~ normal(0.0, 1E5);
  tau_between ~ gamma(.001, .001);
  tau_within ~ gamma(.001, .001);
  mu ~ normal(theta, sigma_between);
  for (n in 1:BATCHES)
    y[n] ~ normal(mu[n], sigma_within);
}
generated quantities {
  real sigmasq_between;
  real sigmasq_within;
  sigmasq_between = 1 / tau_between;
  sigmasq_within = 1 / tau_within;
}
"
y = [1545 1540 1595 1445 1595;
     1520 1440 1555 1550 1440;
     1630 1455 1440 1490 1605;
     1595 1515 1450 1520 1560;
     1510 1465 1635 1480 1580;
     1495 1560 1545 1625 1445]

m = StanModel("dyes", dyes)
fit = stan(m; data = Dict(:BATCHES => 6, :SAMPLES => 5, :y => y), seed = 1)
fit2 = stan(m; data = (BATCHES = 6, SAMPLES = 5, y = y), seed = 1)

# Regroup the Chains sections: the batch means get their own.
chns = Chains(fit)
mus = filter(n -> startswith(String(n), "mu."), names(chns))
chn = set_section(chns, Dict(
    :parameters => ["theta", "tau_between", "tau_within", "sigma_between",
                    "sigma_within", "sigmasq_between", "sigmasq_within"],
    :mu => String.(mus),
    :internals => String.(names(chns, :internals))))
chn |> display
describe(chn; sections = [:mu]) |> display

# The same data in either container gives the same draws for the same seed.
@test stan_variable(fit, :theta) == stan_variable(fit2, :theta)
@test length(mus) == 6
@test mean(stan_variable(fit, :theta)) ≈ 1527 rtol = 0.05
