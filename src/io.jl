struct MemorySource <: AbstractSource
    rows::RowTable
end

struct DelimitedFileSource <: AbstractSource
    path::String
    delim::Char
    has_header::Bool
    missing_strings::Set{String}
end

DelimitedFileSource(path::AbstractString; delim::Char=',', has_header::Bool=true, missing_strings=["", "NA", "NaN", "null", "missing"]) =
    DelimitedFileSource(String(path), delim, has_header, Set(String.(missing_strings)))

struct MemorySink <: AbstractSink end

struct DelimitedFileSink <: AbstractSink
    path::String
    delim::Char
end

DelimitedFileSink(path::AbstractString; delim::Char=',') = DelimitedFileSink(String(path), delim)

function load(source::MemorySource)
    return deepcopy(source.rows)
end

function _parse_scalar(value::AbstractString, missing_strings::Set{String})
    stripped = strip(value)
    stripped in missing_strings && return missing

    lower = lowercase(stripped)
    if lower == "true"
        return true
    elseif lower == "false"
        return false
    end

    maybe_int = tryparse(Int, stripped)
    maybe_int !== nothing && return maybe_int

    maybe_float = tryparse(Float64, stripped)
    maybe_float !== nothing && return maybe_float

    return stripped
end

function load(source::DelimitedFileSource)
    lines = readlines(source.path)
    isempty(lines) && return RowTable()

    raw = [split(line, source.delim) for line in lines if !isempty(strip(line))]
    isempty(raw) && return RowTable()

    headers = if source.has_header
        Symbol.(strip.(raw[1]))
    else
        ncols = length(raw[1])
        Symbol.("col_" .* string.(1:ncols))
    end

    start_idx = source.has_header ? 2 : 1
    rows = NamedTuple[]

    for fields in raw[start_idx:end]
        if length(fields) != length(headers)
            throw(ArgumentError("row has $(length(fields)) columns but expected $(length(headers))"))
        end
        values = map(v -> _parse_scalar(v, source.missing_strings), fields)
        push!(rows, NamedTuple{Tuple(headers)}(Tuple(values)))
    end

    return rows
end

function save(rows::RowTable, sink::MemorySink)
    return deepcopy(rows)
end

function _stringify(value)
    ismissing(value) && return ""
    return string(value)
end

function save(rows::RowTable, sink::DelimitedFileSink)
    if isempty(rows)
        open(sink.path, "w") do io
            write(io, "")
        end
        return sink.path
    end

    headers = collect(_rowkeys(rows))

    open(sink.path, "w") do io
        println(io, join(string.(headers), sink.delim))
        for row in rows
            values = [_stringify(getproperty(row, key)) for key in headers]
            println(io, join(values, sink.delim))
        end
    end

    return sink.path
end
