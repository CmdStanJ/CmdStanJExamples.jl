# Diagnose: compare the model's gradients with finite differences.
using CmdStanJ, DataFrames, Test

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
data = Dict("N" => 10, "y" => [0, 1, 0, 1, 0, 0, 0, 0, 0, 1])
m = StanModel("bernoulli", bernoulli)

d = stan(m, Diagnose(); data)
DataFrame(d) |> display      # param_idx, value, model, finite_diff, error

@test all(abs.(DataFrame(d).error) .< 1e-6)
