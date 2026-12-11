"""
    CmdStanExamples

The Stan.jl v10 examples, rewritten for [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl).
Each example is a script in `examples/`; [`examples`](@ref) lists them and
[`example_path`](@ref) finds one. `Pkg.test("CmdStanExamples")` runs them all.
"""
module CmdStanExamples

export examples, example_path, data_path

const ROOT = pkgdir(@__MODULE__)

"Absolute path of the examples folder, or of one file in it."
example_path(parts::AbstractString...) = joinpath(ROOT, "examples", parts...)

"Absolute path of a data file shipped with the package."
data_path(file::AbstractString) = joinpath(ROOT, "data", file)

"""
    examples() -> Vector{String}

Every example script, relative to `examples/`, in a sensible running order.
"""
function examples()
    root = example_path()
    files = String[]
    for (dir, _, fs) in walkdir(root), f in fs
        endswith(f, ".jl") && push!(files, relpath(joinpath(dir, f), root))
    end
    sort!(files)
end

end
