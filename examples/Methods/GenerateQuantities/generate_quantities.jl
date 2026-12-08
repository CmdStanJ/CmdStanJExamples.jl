# Generate quantities from existing draws.
#
# v10's stan_generate_quantities(sm, chain) took one chain of the last run.
# Here GenerateQuantities(fitted_params = fit) takes all chains of a result
# (or chosen CSV files) and one CmdStan process handles them.
using CmdstanJ, DataFrames, Statistics, Test

gq = "
data {
  int<lower=0> N;
  array[N] int<lower=0> y;
}
parameters {
  real<lower=0.00001> Theta;
}
model {
  Theta ~ gamma(4, 1000);
  for (n in 1:N)
    y[n] ~ exponential(Theta);
}
generated quantities{
  real y_pred;
  y_pred = exponential_rng(Theta);
}
"
data = Dict("N" => 3, "y" => [100, 950, 450])
m = StanModel("generate_quantities", gq)

fit = stan(m; data, num_chains = 4, seed = 1)
gqs = stan(m, GenerateQuantities(fitted_params = fit); data, seed = 2)
first(DataFrame(gqs), 5) |> display

# Chains 2 and 3 only.
gq23 = stan(m, GenerateQuantities(fitted_params = fit.output_files[2:3]); data)

y_pred = stan_variable(gqs, :y_pred)
@test length(y_pred) == 4000
@test stan_variable(gqs, :Theta) == stan_variable(fit, :Theta)
@test y_pred != stan_variable(fit, :y_pred)              # new draws
@test mean(y_pred) ≈ 412.0 rtol = 0.3
@test length(stan_variable(gq23, :y_pred)) == 2000
