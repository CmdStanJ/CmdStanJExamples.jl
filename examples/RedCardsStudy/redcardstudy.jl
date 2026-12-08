# optional: needs RedCardData.csv (32 MB, from Stan.jl's Examples/RedCardsStudy) in this folder
# Red cards study: within-chain parallelism with reduce_sum.
#
# Compares one process per chain with CmdStan's own chains and C++ threads.
# The C++ threads need a model built with STAN_THREADS (set below).
using CmdstanJ, CSV, DataFrames, Statistics, Test

rcd = CSV.read(joinpath(@__DIR__, "RedCardData.csv"), DataFrame; missingstring = "NA")
rcd = dropmissing(rcd, :rater1)
rcd[!, :rater1] = Float64.(rcd.rater1)

stan_logistic_0 = "
data {
  int<lower=0> N;
  array[N] int<lower=0> n_redcards;
  array[N] int<lower=0> n_games;
  vector[N] rating;
}
parameters {
  vector[2] beta;
}
model {
  beta[1] ~ normal(0, 10);
  beta[2] ~ normal(0, 1);
  n_redcards ~ binomial_logit(n_games, beta[1] + beta[2] * rating);
}
"
stan_logistic_1 = "
functions {
  real partial_sum_lpmf(array[] int slice_n_redcards,
                        int start, int end,
                        array[] int n_games,
                        vector rating,
                        vector beta) {
    return binomial_logit_lupmf(slice_n_redcards |
                               n_games[start:end],
                               beta[1] + beta[2] * rating[start:end]);
  }
}
data {
  int<lower=0> N;
  array[N] int<lower=0> n_redcards;
  array[N] int<lower=0> n_games;
  vector[N] rating;
  int<lower=1> grainsize;
}
parameters {
  vector[2] beta;
}
model {
  beta[1] ~ normal(0, 10);
  beta[2] ~ normal(0, 1);
  target += reduce_sum(partial_sum_lupmf, n_redcards, grainsize,
                       n_games, rating, beta);
}
"
threaded = Dict("STAN_THREADS" => true)
logistic_0 = StanModel("logistic0", stan_logistic_0; cpp_options = threaded)
logistic_1 = StanModel("logistic1", stan_logistic_1; cpp_options = threaded)

data = (N = size(rcd, 1), grainsize = 1, n_redcards = rcd.redCards,
        n_games = rcd.games, rating = rcd.rater1)

function show_beta(fit)
    s = DataFrame(stan_summary(fit))
    s[startswith.(s.name, "beta"), [:name, :Mean, :StdDev, :ESS_bulk, :R_hat]] |> display
    vec(mean(stan_variable(fit, :beta); dims = 1))
end

println("logistic_0, 4 processes:")
@time fit0 = stan(logistic_0; data, num_chains = 4, chains = :processes)
b0 = show_beta(fit0)

println("logistic_1, 4 processes:")
@time fit1 = stan(logistic_1; data, num_chains = 4, chains = :processes)
b1 = show_beta(fit1)

println("logistic_1, 4 CmdStan chains, 4 threads:")
@time fit2 = stan(logistic_1; data, num_chains = 4, num_threads = 4)
b2 = show_beta(fit2)

println("logistic_1, 4 CmdStan chains, 8 threads:")
@time fit3 = stan(logistic_1; data, num_chains = 4, num_threads = 8)
b3 = show_beta(fit3)

@test b1 ≈ b0 rtol = 0.05
@test b2 ≈ b0 rtol = 0.05
@test b3 ≈ b0 rtol = 0.05
