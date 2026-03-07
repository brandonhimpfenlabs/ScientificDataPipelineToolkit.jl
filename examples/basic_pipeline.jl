include(joinpath(@__DIR__, "..", "src", "ScientificDataPipelineToolkit.jl"))
using .ScientificDataPipelineToolkit

rows = [
    (sample="A", temperature=21.0, pressure=100.0, humidity=0.55),
    (sample="B", temperature=24.5, pressure=98.2, humidity=0.48),
    (sample="C", temperature=19.8, pressure=101.1, humidity=0.62),
]

pipeline = Pipeline(
    MemorySource(rows),
    [
        NormalizeColumn(:temperature),
        AddColumn(:temperature_pressure_ratio, row -> row.temperature / row.pressure),
        FilterRows(row -> row.humidity >= 0.5),
    ],
    MemorySink(),
)

result = execute(pipeline)
println("Processed rows:")
println(result)
println()
println("Dataset summary:")
println(summarize(result))
