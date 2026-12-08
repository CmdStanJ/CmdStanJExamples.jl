# A model without data: draws from a bivariate normal.
using CmdstanJ, MCMCChains, Statistics, Test

binormal = "
transformed data {
  matrix[2,2] Sigma;
  vector[2] mu;
  mu[1] = 0.0;
  mu[2] = 0.0;
  Sigma[1,1] = 1.0;
  Sigma[2,2] = 1.0;
  Sigma[1,2] = 0.10;
  Sigma[2,1] = 0.10;
}
parameters {
  vector[2] y;
}
model {
  y ~ multi_normal(mu, Sigma);
}
"
m = StanModel("binormal", binormal)
fit = stan(m; num_chains = 4)

Chains(fit) |> display

y = stan_variable(fit, :y)            # (4000, 2)
@test size(y) == (4000, 2)
@test vec(mean(y; dims = 1)) ≈ [0.0, 0.0] atol = 0.2
@test cor(y[:, 1], y[:, 2]) ≈ 0.1 atol = 0.1
