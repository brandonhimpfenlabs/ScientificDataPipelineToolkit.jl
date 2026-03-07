using Test
include(joinpath(@__DIR__, "..", "src", "ScientificDataPipelineToolkit.jl"))
using .ScientificDataPipelineToolkit

@testset "ScientificDataPipelineToolkit" begin
    rows = [
        (sample="A", value=10.0, quality="ok"),
        (sample="B", value=20.0, quality="ok"),
        (sample="C", value=30.0, quality=missing),
    ]

    @testset "memory pipeline" begin
        pipeline = Pipeline(
            MemorySource(rows),
            [
                DropMissingRows(:quality),
                NormalizeColumn(:value),
                AddColumn(:flag, row -> row.value > 0.5),
            ],
            MemorySink(),
        )

        result = execute(pipeline)
        @test length(result) == 2
        @test result[1].sample == "A"
        @test result[1].value == 0.0
        @test result[2].value == 1.0
        @test result[2].flag == true
    end

    @testset "rename and select" begin
        pipeline = Pipeline(
            MemorySource(rows),
            [
                RenameColumns(:value => :measurement),
                SelectColumns(:sample, :measurement),
            ],
            MemorySink(),
        )

        result = execute(pipeline)
        @test keys(result[1]) == (:sample, :measurement)
        @test result[3].measurement == 30.0
    end

    @testset "summary" begin
        summary = summarize(rows)
        @test summary[:row_count] == 3
        @test summary[:column_count] == 3
        @test summary[:columns][:value][:mean] == 20.0
        @test summary[:columns][:quality][:missing_count] == 1
    end
end
