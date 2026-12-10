# quap: a quadratic (Laplace) approximation at the posterior mode,
# Statistical Rethinking m4.1. Replaces StanQuap.jl's stan_quap.
using CmdStanJ, CmdStanJExamples, CSV, DataFrames, Statistics, Test

df = CSV.read(data_path("Howell1.csv"), DataFrame)
df = filter(row -> row.age >= 18, df)

stan4_1 = "
// Inferring the mean and std
data {
  int N;
  array[N] real<lower=0> h;
}
parameters {
  real<lower=0.1> sigma;
  real<lower=100,upper=180> mu;
}
model {
  // Priors for mu and sigma
  mu ~ normal(178, 20);
  sigma ~ exponential(1);
  // Observed heights
  h ~ normal(mu, sigma);
}
"
data = (N = size(df, 1), h = df.height)
init = (mu = 160.0, sigma = 10.0)

q = quap("s4.1s", stan4_1; data, init)
q |> display                      # mean and sd of each parameter
q.vcov |> display                 # covariance at the mode
stan_variables(q.optimize) |> display

# Draws from the approximation, as from any result.
post = DataFrame(q.laplace)

# Statistical Rethinking: mu ≈ 154.61 (0.41), sigma ≈ 7.73 (0.29)
@test q.coef.mu ≈ 154.6 atol = 0.5
@test q.coef.sigma ≈ 7.73 atol = 0.3
@test sqrt(q.vcov[findfirst(==("mu"), q.names), findfirst(==("mu"), q.names)]) ≈ 0.41 rtol = 0.2
@test size(post, 1) == 4000
