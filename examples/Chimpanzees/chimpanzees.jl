# Collinear predictors (Statistical Rethinking m6.1), read back several ways.
using CmdstanJ, DataFrames, Distributions, Statistics, Test

N = 100
df = DataFrame(height = rand(Normal(10, 2), N), leg_prop = rand(Uniform(0.4, 0.5), N))
df.leg_left = df.leg_prop .* df.height + rand(Normal(0, 0.02), N)
df.leg_right = df.leg_prop .* df.height + rand(Normal(0, 0.03), N)

stan6_1 = "
data {
  int <lower=1> N;
  vector[N] H;
  vector[N] LL;
  vector[N] LR;
}
parameters {
  real a;
  vector[2] b;
  real <lower=0> sigma;
}
model {
  vector[N] mu;
  mu = a + b[1] * LL + b[2] * LR;
  a ~ normal(10, 100);
  b ~ normal(2, 10);
  sigma ~ exponential(1);
  H ~ normal(mu, sigma);
}
"
m6_1s = StanModel("m6.1s", stan6_1)
data = (H = df.height, LL = df.leg_left, LR = df.leg_right, N = size(df, 1))
fit = stan(m6_1s; data, num_chains = 4)

ndf = DataFrame(fit; nested = true)
ndf[1:10, :] |> display

# Only chains 2 and 4 (v10: read_samples(...; chains = [2, 4])).
d = DataFrame(fit)
d24 = d[in.(d.chain, Ref([2, 4])), Not([:chain, :draw])]
mean.(eachcol(d24)) |> display

# Start every chain at the same values.
fit2 = stan(m6_1s; data, num_chains = 4, init = (a = 2.0, b = [1.0, 2.0], sigma = 1.0))
nt = namedtuple(fit2)
vec(mean(nt.b; dims = 1)) |> display

@test size(d24, 1) == 2000
@test size(nt.b) == (4000, 2)
@test mean(nt.sigma) ≈ 0.6 rtol = 0.5
