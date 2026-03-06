struct SelectColumns <: AbstractTransform
    columns::Vector{Symbol}
end
SelectColumns(columns::Vector{Symbol}) = SelectColumns(columns)
SelectColumns(columns::Symbol...) = SelectColumns(collect(columns))

struct RenameColumns <: AbstractTransform
    mapping::Dict{Symbol,Symbol}
end
RenameColumns(mapping::Pair{Symbol,Symbol}...) = RenameColumns(Dict(mapping))

struct FilterRows <: AbstractTransform
    predicate::Function
end

struct DropMissingRows <: AbstractTransform
    columns::Vector{Symbol}
end
DropMissingRows(columns::Vector{Symbol}) = DropMissingRows(columns)
DropMissingRows(columns::Symbol...) = DropMissingRows(collect(columns))

struct AddColumn <: AbstractTransform
    name::Symbol
    func::Function
end

struct MapColumn <: AbstractTransform
    name::Symbol
    func::Function
end

struct NormalizeColumn <: AbstractTransform
    name::Symbol
end

struct ZScoreColumn <: AbstractTransform
    name::Symbol
end

function apply(transform::SelectColumns, rows::RowTable)
    selected = NamedTuple[]
    for row in rows
        pairs = [col => getproperty(row, col) for col in transform.columns]
        push!(selected, (; pairs...))
    end
    return selected
end

function apply(transform::RenameColumns, rows::RowTable)
    renamed = NamedTuple[]
    for row in rows
        pairs = Pair{Symbol,Any}[]
        for key in keys(row)
            new_key = get(transform.mapping, key, key)
            push!(pairs, new_key => getproperty(row, key))
        end
        push!(renamed, (; pairs...))
    end
    return renamed
end

apply(transform::FilterRows, rows::RowTable) = [row for row in rows if transform.predicate(row)]

function apply(transform::DropMissingRows, rows::RowTable)
    return [row for row in rows if all(!ismissing(getproperty(row, col)) for col in transform.columns)]
end

function apply(transform::AddColumn, rows::RowTable)
    augmented = NamedTuple[]
    for row in rows
        value = transform.func(row)
        push!(augmented, merge(row, NamedTuple{(transform.name,)}((value,))))
    end
    return augmented
end

function apply(transform::MapColumn, rows::RowTable)
    mapped = NamedTuple[]
    for row in rows
        current = getproperty(row, transform.name)
        updated = transform.func(current)
        push!(mapped, merge(row, NamedTuple{(transform.name,)}((updated,))))
    end
    return mapped
end

function _numeric_values(rows::RowTable, name::Symbol)
    values = Float64[]
    for row in rows
        value = getproperty(row, name)
        if !ismissing(value)
            value isa Number || throw(ArgumentError("column $(name) must contain numeric values"))
            push!(values, Float64(value))
        end
    end
    isempty(values) && throw(ArgumentError("column $(name) has no numeric values to transform"))
    return values
end

function apply(transform::NormalizeColumn, rows::RowTable)
    values = _numeric_values(rows, transform.name)
    min_val = minimum(values)
    max_val = maximum(values)
    denom = max_val - min_val

    normalized = NamedTuple[]
    for row in rows
        value = getproperty(row, transform.name)
        new_value = if ismissing(value)
            missing
        elseif denom == 0
            0.0
        else
            (Float64(value) - min_val) / denom
        end
        push!(normalized, merge(row, NamedTuple{(transform.name,)}((new_value,))))
    end
    return normalized
end

function apply(transform::ZScoreColumn, rows::RowTable)
    values = _numeric_values(rows, transform.name)
    μ = mean(values)
    σ = std(values)

    standardized = NamedTuple[]
    for row in rows
        value = getproperty(row, transform.name)
        new_value = if ismissing(value)
            missing
        elseif σ == 0
            0.0
        else
            (Float64(value) - μ) / σ
        end
        push!(standardized, merge(row, NamedTuple{(transform.name,)}((new_value,))))
    end
    return standardized
end
