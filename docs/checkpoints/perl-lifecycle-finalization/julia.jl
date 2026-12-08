using LinkedSpecJulia, JSON3

for case in JSON3.read(read(only(ARGS), String))
    compiled = compile_spec(parse_spec(case.source))
    outcomes = map(case.inputs) do input
        events = RuntimeSemanticObservationEvent[]
        run = runtime_parse(LinkedSpecRuntimeEngine(compiled), String(input);
                            semantic_observation_sink = event -> push!(events, event))
        (; input, value = run.value, events = to_json.(events))
    end
    println(JSON3.write((; case.id, outcomes)))
end
