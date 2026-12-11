# CmdStanExamples: plan and v10 mapping

Part of CmdStan.jl phase 5 (see `CmdStan/planning_docs/plan.md`). Ported from
Stan.jl v10.9.0 (commit `c800272`): the union of `Examples/`,
`Examples-Stan-Methods/` and the example copies under `test/`. Where the two
copies differed, the `test/` version's checks were kept. Sources and data only.

## Where each v10 script went

| v10 | here | notes |
|---|---|---|
| `Examples/ARM/Ch03/Kid/kidscore.jl` | `ARM/Ch03/Kid/kidscore.jl` | |
| `Examples/Bernoulli/bernoulli.jl` | `Bernoulli/bernoulli.jl` | AxisKeys, MonteCarloMeasurements dropped |
| `Examples/Bernoulli/bernoulli2.jl` | `Bernoulli/bernoulli2.jl` | no tmpdir copying: each run has its own files |
| `Examples/Binomial`, `Binormal`, `EightSchools` | same | |
| `Examples/Chimpanzees/chimpanzees.jl` | `Chimpanzees/chimpanzees.jl` | `:particles` dropped; chains 2 and 4 by filtering the `DataFrame` |
| `Examples/Chimpanzees/chimpanzees_keyedarray.jl` | – | AxisKeys dropped |
| `Examples/Diagnose/diagnose.jl` | `Diagnose/diagnose.jl` | `diagnose(sm)` → `sampler_diagnostics(fit; print = true)` |
| `Examples/Dyes/dyes.jl`, `dyes_2.jl` | `Dyes/dyes.jl` | merged: Dict and NamedTuple data give the same draws |
| `Examples/LKJ/sr2_m14.6.jl` | `LKJ/sr2_m14.6.jl` | fixed `array[500] vector[2]` (v10 version did not run) |
| `Examples/LKJ/test_LKJ.jl` | `LKJ/test_LKJ.jl` | `sigma` given `<lower=0>`; `sig_figs` via `OutputSettings` |
| `Examples/RedCardsStudy/redcardstudy.jl` | `RedCardsStudy/redcardstudy.jl` | optional; Julia chains → `chains = :processes`, C++ chains → `num_threads` |
| `Examples/RedCardsStudy/timings*.jl` | – | benchmarking scripts with saved results, not ported |
| `Examples/WaffleDivorce/waffle_divorce.jl` | `WaffleDivorce/waffle_divorce.jl` | `:particles` → mean and sd from `stan_variables` |
| `Examples/Walkthrough/walkthrough1-3.jl` | `Walkthrough/` | walkthrough3 optional (GLMakie) |
| `test/Examples/InferenceData` | `InferenceData/` | observed data merged with `from_namedtuple` |
| `test/Examples/PosteriorDB` | `PosteriorDB/` | optional; now also samples the model |
| `Examples-Stan-Methods/Diagnose` | `Methods/Diagnose` | |
| `Examples-Stan-Methods/Generate_Quantities` | `Methods/GenerateQuantities` | all chains at once, or chosen CSV files |
| `Examples-Stan-Methods/Optimize` | `Methods/Optimize` | iterations via `draws`, plus `jacobian = true` |
| `Examples-Stan-Methods/Parse_and_Interpolate` | `Methods/Include` | `include_paths` instead of `cd` |
| `Examples-Stan-Methods/StanQuap/howell1.jl` | `Methods/Quap/howell1.jl` | `stan_quap` → `quap` |
| `Examples-Stan-Methods/Variational` | `Methods/Variational` | |
| – | `Methods/Pathfinder` | new: Pathfinder, then its draws as inits |
| `Examples-Test-Cases/*`, `test/Examples-Test-Cases/*` | CmdStan.jl `test/input_cases.jl` | tests, not examples |

## Open

* A PosteriorDB regression set across all methods (CmdStan.jl phase 5).
* Register alongside CmdStan.jl, or keep as an unregistered companion repo.
