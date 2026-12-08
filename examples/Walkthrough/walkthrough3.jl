# optional: needs GLMakie in the active environment
# Walkthrough 3: plot the posterior of theta.
using CmdstanJ, GLMakie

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
fit = stan(m; data)

density(stan_variable(fit, :theta)) |> display
