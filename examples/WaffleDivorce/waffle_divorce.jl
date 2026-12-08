# Statistical Rethinking m5.1: divorce rate on median age at marriage.
using CmdstanJ, CSV, CmdstanJExamples, DataFrames, MCMCChains, Statistics, StatsBase, Test

df = CSV.read(data_path("WaffleDivorce.csv"), DataFrame)
df.D = zscore(df.Divorce)
df.M = zscore(df.Marriage)
df.A = zscore(df.MedianAgeMarriage)
data = (N = size(df, 1), D = df.D, A = df.A, M = df.M)

stan5_1 = "
data {
  int < lower = 1 > N; // Sample size
  vector[N] D; // Outcome
  vector[N] A; // Predictor
}
parameters {
  real a; // Intercept
  real bA; // Slope (regression coefficients)
  real < lower = 0 > sigma;    // Error SD
}
transformed parameters {
  vector[N] mu;
  for (i in 1:N)
    mu[i] = a + bA * A[i];
}
model {
  a ~ normal(0, 0.2);
  bA ~ normal(0, 0.5);
  sigma ~ exponential(1);
  D ~ normal(mu , sigma);
}
generated quantities {
  vector[N] log_lik;
  for (i in 1:N)
    log_lik[i] = normal_lpdf(D[i] | mu[i], sigma);
}
"
m5_1s = StanModel("m5.1s", stan5_1)
fit = stan(m5_1s; data, num_chains = 4)

nt = namedtuple(fit)
post = (a = nt.a, bA = nt.bA, sigma = nt.sigma)
map(x -> (mean = mean(x), sd = std(x)), post) |> display

Chains(fit) |> display

# Statistical Rethinking: a ≈ 0, bA ≈ -0.57, sigma ≈ 0.82
@test mean(post.a) ≈ 0 atol = 0.1
@test mean(post.bA) ≈ -0.57 atol = 0.1
@test mean(post.sigma) ≈ 0.82 atol = 0.1
@test size(nt.log_lik) == (4000, 50)
