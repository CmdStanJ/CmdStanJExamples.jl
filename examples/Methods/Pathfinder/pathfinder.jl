# Pathfinder: fast approximate draws, then used to start the sampler.
using CmdstanJ, Statistics, Test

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

pf = stan(m, Pathfinder(num_paths = 4); data, seed = 1)
mean(stan_variable(pf, :theta)) |> display

# One init per chain, drawn from the Pathfinder draws.
fit = stan(m; data, init = pf, num_chains = 4, seed = 1)

@test mean(stan_variable(pf, :theta)) ≈ 0.33 atol = 0.1
@test mean(stan_variable(fit, :theta)) ≈ 0.33 rtol = 0.2
@test length(fit.init_files) == 4
