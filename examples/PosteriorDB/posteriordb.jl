# optional: needs PosteriorDB; run it in an environment with PosteriorDB, CmdStan.jl and DataFrames
# Run a posteriordb model and compare with its reference posterior.
using CmdStan, DataFrames, PosteriorDB, Statistics, Test

pdb = PosteriorDB.database()
post = PosteriorDB.posterior(pdb, "eight_schools-eight_schools_centered")
code = PosteriorDB.load(PosteriorDB.implementation(PosteriorDB.model(post), "stan"))
println(code)
data = PosteriorDB.load(PosteriorDB.dataset(post))       # a Dict, ready for stan
ref = DataFrame(PosteriorDB.load(PosteriorDB.reference_posterior(post)))
ref |> display

m = StanModel("eight_schools_centered", code)
fit = stan(m, Sample(delta = 0.95); data)

ref_mu = mean(reduce(vcat, ref.mu))
@test mean(stan_variable(fit, :mu)) ≈ ref_mu atol = 1.5
