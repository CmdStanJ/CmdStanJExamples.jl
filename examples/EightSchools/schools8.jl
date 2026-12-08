# Eight schools, non-centered.
using CmdstanJ, DataFrames, MCMCChains, Statistics, Test

eightschools = "
data {
  int<lower=0> J; // number of schools
  array[J] real y; // estimated treatment effects
  array[J] real<lower=0> sigma; // s.e. of effect estimates
}
parameters {
  real mu;
  real<lower=0> tau;
  array[J] real eta;
}
transformed parameters {
  array[J] real theta;
  for (j in 1:J)
    theta[j] = mu + tau * eta[j];
}
model {
  eta ~ normal(0, 1);
  y ~ normal(theta, sigma);
}
"
# CmdStan ignores data the program doesn't declare (`tau` here).
data = Dict("J" => 8,
  "y" => [28,  8, -3,  7, -1,  1, 18, 12],
  "sigma" => [15, 10, 16, 11,  9, 11, 10, 18],
  "tau" => 25)

m = StanModel("schools8", eightschools)
fit = stan(m; data, num_chains = 4)

Chains(fit) |> display

ndf = DataFrame(fit; nested = true)   # eta and theta as one vector per draw
ndf[1:5, [:chain, :draw, :mu, :tau, :eta]] |> display

theta = stan_variable(fit, :theta)
@test size(ndf, 1) == 4000
@test length(ndf.eta[1]) == 8
@test mean(stan_variable(fit, :mu)) ≈ 7.64 rtol = 0.5
@test mean(stan_variable(fit, :tau)) ≈ 6.50 rtol = 0.5
@test mean(theta[:, 1]) ≈ 11.1 rtol = 0.5
@test mean(theta[:, 8]) ≈ 8.3 rtol = 0.5
