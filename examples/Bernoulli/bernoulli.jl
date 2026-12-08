# Bernoulli: the "hello world" of Stan, read back in several forms.
using CmdstanJ, DataFrames, MCMCChains, Statistics, Test

bernoulli = "
data {
  int<lower=1> N;
  array[N] int<lower=0,upper=1> y;
}
parameters {
  real<lower=0,upper=1> theta;
}
model {
  theta ~ beta(1,1);
  y ~ bernoulli(theta);
}
"
data = (N = 10, y = [0, 1, 0, 1, 0, 0, 0, 0, 0, 1])

# Compiled once; the executable is cached, so a new session doesn't rebuild it.
m = StanModel("bernoulli", bernoulli)
fit = stan(m, Sample(); data, num_chains = 4, seed = 123)

chns = Chains(fit)                     # MCMCChains
chns |> display

df = DataFrame(fit)                    # one row per draw, chain and draw columns
first(df, 5) |> display

s = DataFrame(stan_summary(fit))       # CmdStan's stansummary
s[s.name .== "theta", [:name, :Mean, :ESS_bulk, :R_hat]] |> display

@test size(df, 1) == 4000
@test mean(stan_variable(fit, :theta)) ≈ 0.33 rtol = 0.2
@test s[s.name .== "theta", :Mean][1] ≈ 0.33 rtol = 0.2
