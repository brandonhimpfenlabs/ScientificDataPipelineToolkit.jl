abstract type AbstractSource end
abstract type AbstractTransform end
abstract type AbstractSink end

const RowTable = AbstractVector{<:NamedTuple}

struct Pipeline
    source::AbstractSource
    transforms::Vector{AbstractTransform}
    sink::AbstractSink
end

"""
    _rowkeys(rows)

Return the keys of the first row or an empty tuple for empty datasets.
"""
function _rowkeys(rows::RowTable)
    isempty(rows) ? () : keys(first(rows))
end

"""
    _ensure_rows(value)

Validate that a returned value looks like a row table.
"""
function _ensure_rows(value)
    if !(value isa AbstractVector{<:NamedTuple})
        throw(ArgumentError("expected a vector of NamedTuple rows"))
    end
    return value
end
