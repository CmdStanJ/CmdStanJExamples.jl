# Optimize: the posterior mode, with and without the saved iterations.
using CmdstanJ, Test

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

opt = stan(m, Optimize(); data)
stan_variables(opt) |> display          # (theta = 0.3,)
method_variables(opt) |> display        # lp__

# save_iterations: every iteration is a row of draws(opt2); stan_variable
# still gives the optimum (the last row).
opt2 = stan(m, Optimize(save_iterations = true); data)
iters = draws(opt2)[:, findfirst(==("theta"), column_names(opt2)), 1]
iters |> display

# jacobian = true: the mode on the unconstrained scale (a MAP estimate).
opt3 = stan(m, Optimize(jacobian = true); data)

@test stan_variables(opt).theta ≈ 0.3 atol = 0.001
@test length(iters) > 1
@test iters[end] == stan_variable(opt2, :theta)
@test iters[end] ≈ 0.3 rtol = 0.01
@test stan_variables(opt3).theta > stan_variables(opt).theta
