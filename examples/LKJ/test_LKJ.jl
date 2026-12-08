# A covariance matrix two ways: corr_matrix with lkj_corr, and its Cholesky factor.
using CmdstanJ, DataFrames, Distributions, LinearAlgebra, Statistics, Test

Omega = [1 0.3 0.2; 0.3 1 0.1; 0.2 0.1 1]
sigma = [1, 2, 3]
Sigma = diagm(sigma) * Omega * diagm(sigma)
N = 100
y = rand(MvNormal([0, 0, 0], Sigma), N)

stan1_0 = "
data {
  int<lower=1> N; // number of observations
  int<lower=1> J; // dimension of observations
  array[N] vector[J] y; // observations
  vector[J] Zero; // a vector of Zeros (fixed means of observations)
}
parameters {
  corr_matrix[J] Omega;
  vector<lower=0>[J] sigma; // v10 left sigma unbounded
}
transformed parameters {
  cov_matrix[J] Sigma;
  Sigma = quad_form_diag(Omega, sigma);
}
model {
  y ~ multi_normal(Zero,Sigma); // sampling distribution of the observations
  sigma ~ cauchy(0, 5); // prior on the standard deviations
  Omega ~ lkj_corr(1); // LKJ prior on the correlation matrix
}"
stan2_0 = "
data {
  int<lower=1> N; // number of observations
  int<lower=1> J; // dimension of observations
  array[N] vector[J] y; // observations
  vector[J] Zero; // a vector of Zeros (fixed means of observations)
}
parameters {
  cholesky_factor_corr[J] Lcorr;
  vector<lower=0>[J] sigma; // v10 left sigma unbounded
}
model {
  y ~ multi_normal_cholesky(Zero, diag_pre_multiply(sigma, Lcorr));
  sigma ~ cauchy(0, 5);
  Lcorr ~ lkj_corr_cholesky(1);
}
generated quantities {
  matrix[J,J] Omega;
  matrix[J,J] Sigma;
  Omega = multiply_lower_tri_self_transpose(Lcorr);
  Sigma = quad_form_diag(Omega, sigma);
}"
# `array[N] vector[J] y` is an N×J matrix in Julia.
data = (N = N, J = 3, y = Matrix(transpose(y)), Zero = zeros(3))

fit1 = stan(StanModel("stan1_0s", stan1_0), Sample(num_samples = 9000); data,
            num_chains = 4, output = OutputSettings(sig_figs = 18))
s1 = DataFrame(stan_summary(fit1))
s1[startswith.(s1.name, "Omega") .| startswith.(s1.name, "sigma"), [:name, :Mean, :StdDev, :R_hat]] |> display

fit2 = stan(StanModel("stan2_0s", stan2_0), Sample(num_samples = 9000); data, num_chains = 4)
s2 = DataFrame(stan_summary(fit2))
s2[startswith.(s2.name, "sigma"), [:name, :Mean, :StdDev, :R_hat]] |> display

ndf = DataFrame(fit2; nested = true)
Om = stan_variable(fit2, :Omega)          # (36000, 3, 3)
@test size(ndf, 1) == 36000
@testset "nested Omega" begin
    for i in 1:10
        @test ndf.Omega[i] == Om[i, :, :]
    end
end
@test vec(mean(stan_variable(fit2, :sigma); dims = 1)) ≈ [1, 2, 3] rtol = 0.3
@test vec(mean(stan_variable(fit1, :sigma); dims = 1)) ≈
      vec(mean(stan_variable(fit2, :sigma); dims = 1)) rtol = 0.05
