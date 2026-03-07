function execute(pipeline::Pipeline)
    rows = _ensure_rows(load(pipeline.source))
    for transform in pipeline.transforms
        rows = _ensure_rows(apply(transform, rows))
    end
    return save(rows, pipeline.sink)
end

"""
    summarize(rows)

Return a lightweight summary dictionary for a row-table dataset.
"""
function summarize(rows::AbstractVector{<:NamedTuple})
    column_names = collect(_rowkeys(rows))
    nrows = length(rows)

    columns = Dict{Symbol,Dict{Symbol,Any}}()
    for name in column_names
        values = [getproperty(row, name) for row in rows]
        missing_count = count(ismissing, values)
        present = [v for v in values if !ismissing(v)]
        inferred_type = isempty(present) ? Missing : typeof(first(present))

        col_summary = Dict{Symbol,Any}(
            :missing_count => missing_count,
            :inferred_type => inferred_type,
            :unique_count => length(unique(present)),
        )

        if !isempty(present) && all(v isa Number for v in present)
            numeric = Float64.(present)
            col_summary[:min] = minimum(numeric)
            col_summary[:max] = maximum(numeric)
            col_summary[:mean] = mean(numeric)
        end

        columns[name] = col_summary
    end

    return Dict(
        :row_count => nrows,
        :column_count => length(column_names),
        :columns => columns,
    )
end
