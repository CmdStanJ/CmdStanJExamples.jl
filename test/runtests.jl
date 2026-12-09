# Run every CmdstanJ example as a test.
#
# Each example runs in its own module, in its own testset, so a failing
# example does not stop the others. Output goes to test/logs/<example>.log and
# one line per example is printed; on failure the relevant part of the log is
# shown. Environment variables:
#
#   CMDSTANJ_EXAMPLES_VERBOSE=true   print all example output instead
#   CMDSTANJ_EXAMPLES_ALL=true       also run the examples marked optional
#   CMDSTANJ_EXAMPLES=Bernoulli,LKJ  only run examples whose path contains one of these
#
# An example is optional when its first line starts with `# optional:` (it
# needs a package outside this project, a large data file, or a long run).

using CmdstanJExamples, Test

flag(name) = lowercase(get(ENV, name, "false")) in ("true", "1", "yes")

verbose = flag("CMDSTANJ_EXAMPLES_VERBOSE")
run_all = flag("CMDSTANJ_EXAMPLES_ALL")
only = filter(!isempty, split(get(ENV, "CMDSTANJ_EXAMPLES", ""), ','))

TestDir = @__DIR__
LogDir = joinpath(TestDir, "logs")

optional_reason(path) = (l = first(eachline(path)); startswith(l, "# optional:") ?
    strip(l[length("# optional:")+1:end]) : nothing)

# From the first test failure onwards, or else (an exception) the last lines.
function print_log_excerpt(logfile; n = 40)
    isfile(logfile) || return println("  (no log: the example failed before it started)")
    lines = readlines(logfile)
    first_fail = findfirst(l -> occursin(r"Test Failed at|Error During Test", l), lines)
    range = isnothing(first_fail) ? (max(1, length(lines) - n + 1):length(lines)) :
                                    (first_fail:min(length(lines), first_fail + 14))
    println("  ---- $(relpath(logfile, TestDir)), lines $(first(range))-$(last(range)) of $(length(lines)) ----")
    foreach(l -> println("  ", l), lines[range])
    println("  ----")
end

run_example(path) = cd(() -> Base.include(Module(), path), dirname(path))

if !(haskey(ENV, "CMDSTAN") || haskey(ENV, "JULIA_CMDSTAN_HOME"))
    # On CI a missing CmdStan is a setup error, not a reason to skip.
    get(ENV, "CI", "false") == "true" && error("CMDSTAN not set on CI")
    println("\nCMDSTAN or JULIA_CMDSTAN_HOME not set. Skipping the examples.")
else
    verbose || mkpath(LogDir)
    @testset "CmdstanJ examples" verbose = true begin
        for example in examples()
            isempty(only) || any(o -> occursin(o, example), only) || continue
            path = example_path(example)
            reason = optional_reason(path)
            if reason !== nothing && !run_all
                println("- $example (optional, skipped: $reason)")
                continue
            end
            @testset "$example" begin
                if verbose
                    println("\n* $example *\n")
                    run_example(path)
                else
                    # Flat file name; `example` has `\` separators on Windows.
                    logfile = joinpath(LogDir, replace(example, r"[/\\]" => "_", r"\.jl$" => ".log"))
                    println("* $example")
                    ok = false
                    try
                        open(logfile, "w") do io
                            redirect_stdio(stdout = io, stderr = io) do
                                # Displays and loggers keep the original streams.
                                pushdisplay(TextDisplay(io))
                                try
                                    Base.CoreLogging.with_logger(Base.CoreLogging.SimpleLogger(io)) do
                                        run_example(path)
                                    end
                                finally
                                    popdisplay()
                                end
                            end
                        end
                        ok = !occursin(r"Test Failed at|Error During Test", read(logfile, String))
                    finally
                        ok || print_log_excerpt(logfile)
                    end
                end
            end
        end
    end
end
