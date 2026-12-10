# Inferring a rate, with prior and posterior predictive draws.
using CmdStanJ, MCMCChains, Statistics, Test

binomial = "
data {
  int<lower=1> n;
  int<lower=0> k;
}
parameters {
  real<lower=0,upper=1> theta;
  real<lower=0,upper=1> thetaprior;
}
model {
  // Prior distribution for rate theta
  theta ~ beta(1, 1);
  thetaprior ~ beta(1, 1);
  // Observed counts
  k ~ binomial(n, theta);
}
generated quantities {
  int<lower=0> postpredk;
  int<lower=0> priorpredk;
  postpredk = binomial_rng(n, theta);
  priorpredk = binomial_rng(n, thetaprior);
}
"
m = StanModel("binomial", binomial)
fit = stan(m; data = (n = 10, k = 5))

Chains(fit) |> display

post = stan_variables(fit)
@test post.postpredk isa Vector{Int}          # declared int
@test mean(post.theta) ≈ 0.5 rtol = 0.1
@test mean(post.postpredk) ≈ 5 rtol = 0.2

stan_summary(fit; print=true);

