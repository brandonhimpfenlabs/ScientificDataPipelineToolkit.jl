# Roadmap

## Near term

- Add safer CSV parsing for quoted values and escaped delimiters.
- Add schema validation and type assertions.
- Add row provenance metadata.
- Add configurable pipeline logging.
- Add file hashing utilities for reproducibility.
- Add column-level validation helpers.

## Medium term

- Configuration-driven pipelines via TOML or YAML.
- Optional adapters for Parquet, Arrow, HDF5, and NetCDF.
- Batch directory ingestion for instrument-generated files.
- Partitioned output writing for larger datasets.
- Better summary and profiling reports.

## Longer term

- Data lineage tracking.
- Scientific workflow presets.
- Pipeline graph execution.
- Optional integration with DataFrames.jl and Tables.jl.
- Benchmark suite for scientific data processing workloads.
