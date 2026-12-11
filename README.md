# CmdStanExamples

The Stan.jl v10 examples, rewritten for [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl). Each example
is a plain script in `examples/` with `@test` checks of its results.

| Folder | What it shows |
|---|---|
| `Bernoulli`, `Binomial`, `Binormal`, `EightSchools`, `Walkthrough` | basic sampling; results as `Chains`, `DataFrame` (flat or nested), `stan_variables`, `stan_summary` |
| `ARM`, `Chimpanzees`, `Dyes`, `LKJ`, `WaffleDivorce` | regression and multivariate models; data as `Dict` (String or Symbol keys) or `NamedTuple`; inits |
| `Diagnose` | a badly sampling funnel against its non-centered version |
| `InferenceData` | `inferencedata` with warmup, log likelihood, posterior predictive and observed data |
| `Methods/*` | `Optimize`, `Variational`, `Pathfinder` (and as inits), `Diagnose`, `GenerateQuantities`, `quap`, `#include` |
| `PosteriorDB`, `RedCardsStudy`, `Walkthrough/walkthrough3.jl` | optional (see [below](#optional-examples)) |

## Getting started

You need Julia 1.11 or later and
[CmdStan](https://mc-stan.org/docs/cmdstan-guide/installation.html) 2.40 or
later, with the environment variable `CMDSTAN` (or `JULIA_CMDSTAN_HOME`) set
to its folder.

CmdStanExamples is not registered, so clone it and install its packages:

```bash
git clone https://github.com/StanJulia/CmdStanExamples.jl.git CmdStanExamples
cd CmdStanExamples
julia --project=. -e 'using Pkg; Pkg.instantiate()'
```

Run all commands below from this folder. To run one example:

```bash
julia --project=. examples/Bernoulli/bernoulli.jl
```

## Running the tests

The tests run every example, except the optional ones, and check its results:

```bash
julia --project=. test/runtests.jl
```

`Pkg.test()` does the same. Without `CMDSTAN` or `JULIA_CMDSTAN_HOME` the
examples are skipped. Each example's output goes to `test/logs/`; if one
fails, the relevant part of its log is printed.

These environment variables change what is run:

| Variable | Effect |
|---|---|
| `CMDSTAN_EXAMPLES=Bernoulli,LKJ` | only run examples whose path contains one of these |
| `CMDSTAN_EXAMPLES_VERBOSE=true` | print the output instead of logging it |
| `CMDSTAN_EXAMPLES_ALL=true` | include the optional examples |

For example, on macOS or Linux:

```bash
CMDSTAN_EXAMPLES=Bernoulli,LKJ julia --project=. test/runtests.jl
```

## Optional examples

Three examples need something this project does not include, so the tests skip
them. An example is optional when its first line starts with `# optional:`,
which says what it needs.

**`PosteriorDB`** compares a model with its reference posterior. It needs the
PosteriorDB package; this runs it in a temporary environment:

```bash
julia -e 'using Pkg; Pkg.activate(temp = true); Pkg.add(["PosteriorDB", "CmdStan", "DataFrames"]); include("examples/PosteriorDB/posteriordb.jl")'
```

**`Walkthrough/walkthrough3.jl`** plots a posterior. It needs GLMakie; `-i`
keeps Julia, and so the plot window, open:

```bash
julia -i -e 'using Pkg; Pkg.activate(temp = true); Pkg.add(["GLMakie", "CmdStan"]); include("examples/Walkthrough/walkthrough3.jl")'
```

**`RedCardsStudy`** compares ways to run chains and threads. It needs a 32 MB
data file from Stan.jl; download it once, then run the example (it takes a few
minutes):

```bash
curl -fL -o examples/RedCardsStudy/RedCardData.csv https://raw.githubusercontent.com/StanJulia/Stan.jl/master/Examples/RedCardsStudy/RedCardData.csv
julia --project=. examples/RedCardsStudy/redcardstudy.jl
```

`CMDSTAN_EXAMPLES_ALL=true` runs these three with the tests. They fail if the
data file is missing, or if PosteriorDB and GLMakie are not installed in your
default Julia environment; then use `test/runtests.jl`, not `Pkg.test()`,
which cannot see that environment.

The unchanged v10 scripts are kept in
`CmdStanCompatibilityLayer/test/v10` as that package's tests. See
[planning_docs/plan.md](planning_docs/plan.md) for how the examples map to v10.

## License

MIT, see [LICENSE.md](LICENSE.md).
