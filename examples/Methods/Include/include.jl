# #include of Stan files, and Julia string interpolation into the program.
#
# The folders searched by #include are given with `include_paths`; a model
# read from a .stan file also searches that file's folder.
using CmdstanJ, Statistics, Test

shared_file = "shared_funcs.stan"
bernoulli = "
functions {
  #include $(shared_file)
  //#include shared_funcs.stan // a comment
  void model_specific_function(){
      real x = 1.0;
      return;
  }
}
data {
  int<lower=1> N;
  array[N] int<lower=0,upper=1> y;
}
parameters {
  real<lower=0,upper=1> theta;
}
model {
  model_specific_function();
  theta ~ beta(my_function(),1);
  y ~ bernoulli(theta);
}
"
m = StanModel("parse_and_include", bernoulli; include_paths = [@__DIR__])
data = Dict("N" => 10, "y" => [0, 1, 0, 1, 0, 0, 0, 0, 0, 1])
fit = stan(m; data, num_chains = 4)

stan_summary(fit; print = true)
@test mean(stan_variable(fit, :theta)) ≈ 0.33 rtol = 0.1
