# One compiled model, two runs with different settings.
#
# In Stan.jl v10 a second run overwrote the first one's files unless the
# model was copied to a new tmpdir. In CmdstanJ every run gets its own files
# (`<name>_sample_run<k>_<chain>.csv`), so both results stay readable.
using CmdstanJ, DataFrames, Statistics, Test

bernoulli = "
data {
  int<lower=0> N;
  array[N] int<lower=0, upper=1> y;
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

m = StanModel("bernoulli2", bernoulli; tmpdir = mktempdir())
method = Sample(num_warmup = 1000, num_samples = 1000, thin = 1,
                save_warmup = true, delta = 0.85)
fit1 = stan(m, method; data, num_chains = 4, seed = 1)
fit2 = stan(m, method; data, num_chains = 4, seed = 2)

fit1.output_files .|> basename |> display
fit2.output_files .|> basename |> display

df1 = DataFrame(fit1; warmup = true)    # warmup draws included
df2 = DataFrame(fit2; warmup = true)
DataFrame(run1 = df1.theta[1001:1006], run2 = df2.theta[1001:1006]) |> display

stan_summary(fit1; print = true)

@test fit1.output_files != fit2.output_files
@test size(df1, 1) == 4 * 2000
@test df1.theta != df2.theta
@test mean(stan_variable(fit2, :theta)) ≈ 0.33 rtol = 0.2
