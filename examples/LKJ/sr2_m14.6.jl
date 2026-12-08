# Statistical Rethinking m14.6: an instrumental variable with a correlation matrix.
using CmdstanJ, DataFrames, Distributions, Statistics, StatsBase, Test

N = 500
U_sim = rand(Normal(), N)
Q_sim = sample(1:4, N; replace = true)
E_sim = [rand(Normal(U_sim[i] + Q_sim[i])) for i in 1:N]
W_sim = [rand(Normal(U_sim[i] + 0 * Q_sim[i])) for i in 1:N]
data = (W = standardize(ZScoreTransform, W_sim),
        E = standardize(ZScoreTransform, E_sim),
        Q = standardize(ZScoreTransform, Float64.(Q_sim)))

stan14_6 = "
data{
    vector[500] W;
    vector[500] E;
    vector[500] Q;
}
parameters{
    real aE;
    real aW;
    real bQE;
    real bEW;
    corr_matrix[2] Rho;
    vector<lower=0>[2] Sigma;
}
model{
    vector[500] muW;
    vector[500] muE;
    Sigma ~ exponential( 1 );
    Rho ~ lkj_corr( 2 );
    bEW ~ normal( 0 , 0.5 );
    bQE ~ normal( 0 , 0.5 );
    aW ~ normal( 0 , 0.2 );
    aE ~ normal( 0 , 0.2 );
    for ( i in 1:500 ) {
        muE[i] = aE + bQE * Q[i];
    }
    for ( i in 1:500 ) {
        muW[i] = aW + bEW * E[i];
    }
    {
        array[500] vector[2] YY;   // v10 had array[2] vector[500]
        array[500] vector[2] MU;
        for ( j in 1:500 ) MU[j] = [ muW[j] , muE[j] ]';
        for ( j in 1:500 ) YY[j] = [ W[j] , E[j] ]';
        YY ~ multi_normal( MU , quad_form_diag(Rho , Sigma) );
    }
}"
m14_6s = StanModel("m14_6s", stan14_6)
fit = stan(m14_6s; data, num_chains = 4)

s = DataFrame(stan_summary(fit))
s[findfirst(==("aE"), s.name):end, [:name, :Mean, :StdDev, Symbol("5%"), Symbol("95%"), :ESS_bulk, :R_hat]] |> display

#=
> precis( m14.6 , depth=3 )
          mean   sd  5.5% 94.5% n_eff Rhat4
aE        0.00 0.04 -0.06  0.06  1669     1
aW        0.00 0.04 -0.07  0.07  1473     1
bQE       0.59 0.03  0.53  0.64  1396     1
bEW      -0.05 0.07 -0.17  0.07   954     1
Rho[1,2]  0.54 0.05  0.46  0.62  1010     1
Sigma[1]  1.02 0.04  0.96  1.10  1011     1
Sigma[2]  0.81 0.03  0.77  0.85  1656     1
=#

ndf = DataFrame(fit; nested = true)
@test size(ndf, 1) == 4000
@test size(ndf.Rho[1]) == (2, 2)
@test mean(stan_variable(fit, :bQE)) > 0.3        # simulated: E depends on Q
