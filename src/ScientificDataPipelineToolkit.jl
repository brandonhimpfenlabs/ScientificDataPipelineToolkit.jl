module ScientificDataPipelineToolkit

using Statistics

include("types.jl")
include("io.jl")
include("transforms.jl")
include("pipeline.jl")

export Pipeline,
       execute,
       summarize,
       MemorySource,
       DelimitedFileSource,
       MemorySink,
       DelimitedFileSink,
       SelectColumns,
       RenameColumns,
       FilterRows,
       DropMissingRows,
       AddColumn,
       MapColumn,
       NormalizeColumn,
       ZScoreColumn

end
