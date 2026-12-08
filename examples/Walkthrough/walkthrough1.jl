# Walkthrough 1: run a model and look at the draws as a DataFrame.
using CmdstanJ, DataFrames, Statistics, Test

bernoulli = "
data {
  int<lower=0> N;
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
m = StanModel("bernoulli", bernoulli)
data = Dict("N" => 10, "y" => [0, 1, 0, 1, 0, 0, 0, 0, 0, 1])
fit = stan(m; num_chains = 4, data)

df = DataFrame(fit)
df |> display

@test sort(unique(df.chain)) == 1:4
@test mean(df.theta) ≈ 0.33 rtol = 0.2
