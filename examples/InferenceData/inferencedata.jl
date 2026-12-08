# Eight schools as an InferenceObjects.InferenceData, with warmup, log
# likelihood, posterior predictive and observed data groups.
using CmdstanJ, DataFrames, InferenceObjects, Test

stan_schools = """
data {
    int<lower=0> J;
    array[J] real y;
    array[J] real<lower=0> sigma;
}
parameters {
    real mu;
    real<lower=0> tau;
    array[J] real theta_tilde;
}
transformed parameters {
    array[J] real theta;
    for (j in 1:J)
        theta[j] = mu + tau * theta_tilde[j];
}
model {
    mu ~ normal(0, 5);
    tau ~ cauchy(0, 5);
    theta_tilde ~ normal(0, 1);
    y ~ normal(theta, sigma);
}
generated quantities {
    vector[J] log_lik;
    vector[J] y_hat;
    for (j in 1:J) {
        log_lik[j] = normal_lpdf(y[j] | theta[j], sigma[j]);
        y_hat[j] = normal_rng(theta[j], sigma[j]);
    }
}
""";
data = (J = 8,
        y = [28.0, 8.0, -3.0, 7.0, -1.0, 1.0, 18.0, 12.0],
        sigma = [15.0, 10.0, 16.0, 11.0, 9.0, 11.0, 10.0, 18.0])

m_schools = StanModel("eight_schools", stan_schools)
fit = stan(m_schools, Sample(save_warmup = true); data, num_chains = 4)

dims = (; theta = [:school], theta_tilde = [:school], log_lik = [:school], y_hat = [:school])
idata = inferencedata(fit; log_likelihood_var = :log_lik,
                      posterior_predictive_var = :y_hat, dims)
idata = merge(idata, from_namedtuple(; observed_data = (y = data.y,), dims = (; y = [:school])))
idata |> display

@test :posterior in propertynames(idata)
@test :warmup_posterior in propertynames(idata)
@test :log_likelihood in propertynames(idata)
@test :posterior_predictive in propertynames(idata)
@test :observed_data in propertynames(idata)
@test size(idata.posterior[:theta]) == (1000, 4, 8)
@test !haskey(idata.posterior, :log_lik)
