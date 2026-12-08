# Variational (ADVI): an approximate posterior.
using CmdstanJ, DataFrames, Statistics, Test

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

vi = stan(m, Variational(output_samples = 2000); data, seed = 1)
variational_params(vi) |> display       # the approximation's mean
first(DataFrame(vi), 5) |> display      # draws from the approximation

@test length(stan_variable(vi, :theta)) == 2000
@test mean(stan_variable(vi, :theta)) ≈ 0.33 atol = 0.1
