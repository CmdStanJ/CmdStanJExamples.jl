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
| `PosteriorDB`, `RedCardsStudy`, `Walkthrough/walkthrough3.jl` | optional (see below) |

Run one example:

```julia
julia --project=. examples/Bernoulli/bernoulli.jl
```

Run them all as tests (needs `CMDSTAN` or `JULIA_CMDSTAN_HOME`):

```julia
julia --project=. test/runtests.jl
```

Each example's output goes to `test/logs/`; set `CMDSTAN_EXAMPLES_VERBOSE=true`
to print it, `CMDSTAN_EXAMPLES=Bernoulli,LKJ` to run a subset, and
`CMDSTAN_EXAMPLES_ALL=true` to include the optional examples. An example is
optional when its first line starts with `# optional:`, which says what it
needs: GLMakie, PosteriorDB (run it in its own environment), or
`RedCardData.csv` (32 MB, copy it from Stan.jl's `Examples/RedCardsStudy`).

The unchanged v10 scripts are kept in
`CmdStanCompatibilityLayer/test/v10` as that package's tests. See
[planning_docs/plan.md](planning_docs/plan.md) for how the examples map to v10.

## License

MIT, see [LICENSE.md](LICENSE.md).
