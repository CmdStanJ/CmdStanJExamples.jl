# Walkthrough 2: simulated data, inits, and the ways to read results.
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

fit1 = stan(m6_1s, Sample(delta = 0.85); data, num_chains = 4)
ndf = DataFrame(fit1; nested = true)     # b as one 2-vector per draw
ndf[1:10, :] |> display

init = (a = 2.0, b = [1.0, 2.0], sigma = 1.0)
fit2 = stan(m6_1s; data, init, num_chains = 4)

stan_summary(fit2; print = true)         # stansummary's report
post = DataFrame(fit2)                   # flat: b.1, b.2
nt = namedtuple(fit2)                    # b is (4000, 2)
nt.b |> size |> display
b_mean = vec(mean(nt.b; dims = 1))
b_mean |> display

@test size(nt.b) == (4000, 2)
@test "b.1" in names(post)
# The legs are nearly collinear: only the sum of the slopes is well determined.
@test sum(b_mean) ≈ 1 / 0.45 rtol = 0.2
