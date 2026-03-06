# Scientific Data Pipeline Toolkit

A lightweight Julia toolkit for building reproducible scientific data pipelines.

This project provides a small but practical foundation for:

- loading tabular data from CSV-like files.
- transforming records through composable pipeline steps.
- cleaning and normalizing scientific datasets.
- exporting processed results to delimited files.
- generating simple dataset summaries for validation and QA.

It is intentionally lightweight and dependency-free in its initial form so it can serve as a clean starting point for a broader research data tooling ecosystem under **Brandon Himpfen Labs**.

## Status

Early scaffold / initial open-source release.

## Features

- Composable `Pipeline` abstraction
- `MemorySource` and `DelimitedFileSource`
- `MemorySink` and `DelimitedFileSink`
- Row-level transforms:
  - `SelectColumns`
  - `RenameColumns`
  - `FilterRows`
  - `DropMissingRows`
  - `AddColumn`
  - `MapColumn`
  - `NormalizeColumn`
  - `ZScoreColumn`
- Basic dataset profiling via `summarize`
- Standard-library-only implementation

## Project structure

```text
ScientificDataPipelineToolkit/
├── Project.toml
├── README.md
├── LICENSE
├── .gitignore
├── docs/
│   └── ROADMAP.md
├── examples/
│   └── basic_pipeline.jl
├── src/
│   ├── ScientificDataPipelineToolkit.jl
│   ├── io.jl
│   ├── pipeline.jl
│   ├── transforms.jl
│   └── types.jl
└── test/
    └── runtests.jl
```

## Quick start

```julia
include("src/ScientificDataPipelineToolkit.jl")
using .ScientificDataPipelineToolkit

rows = [
    (sample="A", temperature=21.0, pressure=100.0),
    (sample="B", temperature=22.5, pressure=98.5),
    (sample="C", temperature=20.0, pressure=101.2),
]

pipeline = Pipeline(
    MemorySource(rows),
    [
        NormalizeColumn(:temperature),
        AddColumn(:temp_pressure_ratio, row -> row.temperature / row.pressure),
    ],
    MemorySink(),
)

result = run(pipeline)
println(result)
println(summarize(result))
```

## Example

A fuller example is included in [`examples/basic_pipeline.jl`](examples/basic_pipeline.jl).

## Design notes

This first version uses a simple `Vector{NamedTuple}` row model to keep the API easy to understand and easy to extend. That makes it suitable for:

- early-stage scientific tool prototyping.
- small and medium tabular datasets.
- reproducible transformation pipelines.
- future adapters for CSV, Parquet, HDF5, NetCDF, Arrow, or database backends.

## Roadmap

Planned future additions are listed in [`docs/ROADMAP.md`](docs/ROADMAP.md), including:

- richer CSV parsing
- schema validation
- pipeline configuration files
- logging and provenance metadata
- support for common scientific file formats
- optional integration with the Julia data ecosystem

## License

MIT
