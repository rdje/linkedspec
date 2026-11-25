module JuliaCompleteIdentifierValidation

using LinkedSpecJulia, JSON3, Test

const SOURCES = Dict(
    :fixed => "fn normal(value) { return(value) }\nTop::\n /x/ -> Done { return(normal(match_text())) }\nDone: /x/\n",
    :variadic => "fn normal(value, ...items) { return(value) }\nTop::\n /x/ -> Done { return(normal(match_text())) }\nDone: /x/\n",
    :final => "fn normal(value, callback: codeblock) { return(callback()) }\nTop::\n /x/ -> Done { output=normal(match_text()) { return(value) }; return(output) }\nDone: /x/\n",
)

const ROLES = [
    (name = :name, family = :fixed, atom = "normal", projection = "has invalid name"),
    (name = :fixed, family = :fixed, atom = "value", projection = "has invalid parameter"),
    (name = :positional, family = :variadic, atom = "value", projection = "has invalid positional parameter"),
    (name = :rest, family = :variadic, atom = "items", projection = "has invalid rest parameter"),
    (name = :final_fixed, family = :final, atom = "value", projection = "function_definition has invalid fixed parameter"),
    (name = :codeblock, family = :final, atom = "callback", projection = "function_definition has invalid codeblock parameter"),
]

function rewrite_identifiers!(object, atom, replacement)
    if object isa AbstractDict
        for (key, value) in collect(object)
            if key in ("params", "fixed_params", "positional_params") && value isa AbstractVector
                object[key] = Any[item == atom ? replacement : item for item in value]
            elseif key in ("function_name", "rest_param", "codeblock_param") && value == atom
                object[key] = replacement
            elseif key == "parameter_kinds" && value isa AbstractDict
                object[key] = Dict{String,Any}((name == atom ? replacement : name) => kind for (name, kind) in value)
            else
                rewrite_identifiers!(value, atom, replacement)
            end
        end
    elseif object isa AbstractVector
        foreach(value -> rewrite_identifiers!(value, atom, replacement), object)
    end
    return object
end

function mutated(definition, role, value)
    output = deepcopy(definition)
    role.name == :name && (output["name"] = value)
    return rewrite_identifiers!(output, role.atom, value)
end

function observed(operation)
    try
        operation()
        return Dict{String,Any}("returned" => true)
    catch failure
        record = Dict{String,Any}(
            "class" => string(nameof(typeof(failure))),
            "message" => sprint(showerror, failure),
        )
        failure isa SpecValidationException && (record["diagnostic"] = failure.diagnostic)
        return record
    end
end

spec_error(message) = Dict{String,Any}("class" => "SpecValidationException", "message" => message, "diagnostic" => nothing)
projection_error(message) = Dict{String,Any}("class" => "UserFunctionDefinitionException", "message" => message)

function registry_message(role, value)
    role.name == :name && return "invalid user function name '$value'"
    role.name == :rest && return "user function 'normal' has invalid rest parameter '$value'"
    return "user function 'normal' has invalid parameter '$value'"
end

emitter() = LinkedSpecTraceEmitter(trace_config_enabled(LinkedSpecTraceDebug); stdout_io = IOBuffer())
taken(trace, topic, value) = any(event.topic == topic && occursin("taken=$(value ? 1 : 0)", event.details) for event in trace_events(trace))

function stored_identifier(definition, role)
    role.name == :name && return definition.name
    role.name == :rest && return definition.signature.rest_param
    role.name == :codeblock && return last(definition.params)
    return first(definition.params)
end

@testset "Complete Julia function and parameter identifiers" begin
    baselines = Dict{Symbol,Any}()
    for (family, source) in SOURCES
        spec = parse_spec_with_staged_user_function_definitions(source)
        baselines[family] = (
            raw = JSON3.read(JSON3.write(to_json(spec)), Dict{String,Any}),
            nodes = JSON3.read(JSON3.write(parse_user_function_definition_asts(source)), Vector{Dict{String,Any}}),
        )
    end

    @testset "whole-string rejection: $(role.name), $(repr(suffix))" for role in ROLES, suffix in ("\n", "\r\n", "\0", " ", "\t", "é")
        value = role.atom * suffix
        raw = deepcopy(baselines[role.family].raw)
        raw["functions"][1] = mutated(only(raw["functions"]), role, value)
        spec = from_json(SpecFile, raw)
        @test stored_identifier(only(spec.functions), role) == value
        before = JSON3.write(to_json(spec))
        expected = spec_error(registry_message(role, value))
        @test observed(() -> validate_spec(spec)) == expected
        trace = emitter()
        @test observed(() -> validate_spec(spec; trace)) == expected
        @test taken(trace, "julia_frontend:validate_spec:function_registry", false)
        @test observed(() -> compile_spec(spec)) == expected
        @test JSON3.write(to_json(spec)) == before

        nodes = deepcopy(baselines[role.family].nodes)
        nodes[1] = mutated(only(nodes), role, value)
        before_nodes = JSON3.write(nodes)
        expected_projection = projection_error("function_definition node 0 $(role.projection) '$value'")
        @test observed(() -> project_user_function_definition_asts(SOURCES[role.family], nodes)) == expected_projection
        trace = emitter()
        @test observed(() -> project_user_function_definition_asts(SOURCES[role.family], nodes; trace)) == expected_projection
        @test taken(trace, "julia_frontend:function_shell:project:definition", false)
        @test JSON3.write(nodes) == before_nodes
    end

    @testset "reserved function names retain namespace diagnostics" begin
        role = first(ROLES)
        for (name, message) in [
            ("return", "user function 'return' collides with built-in helper/control name 'return'"),
            ("ctx", "user function 'ctx' uses a reserved runtime symbol"),
            ("I", "user function 'I' collides with lifecycle marker 'I'"),
            ("trim", "user function 'trim' collides with built-in helper/control name 'trim'"),
            ("Top", "user function 'Top' collides with rule label 'Top'"),
        ], suffix in ("", "\n")
            value = name * suffix
            raw = deepcopy(baselines[:fixed].raw)
            raw["functions"][1] = mutated(only(raw["functions"]), role, value)
            spec = from_json(SpecFile, raw)
            expected = spec_error(isempty(suffix) ? message : registry_message(role, value))
            @test observed(() -> validate_spec(spec)) == expected
            trace = emitter()
            @test observed(() -> validate_spec(spec; trace)) == expected
            @test taken(trace, "julia_frontend:validate_spec:function_registry", false)
        end
    end

    @testset "reserved parameters retain namespace diagnostics" begin
        for role in ROLES[2:end], suffix in ("", "\n")
            value = "ctx" * suffix
            raw = deepcopy(baselines[role.family].raw)
            raw["functions"][1] = mutated(only(raw["functions"]), role, value)
            spec = from_json(SpecFile, raw)
            expected = spec_error(isempty(suffix) ? "user function 'normal' parameter 'ctx' is reserved" : registry_message(role, value))
            @test observed(() -> validate_spec(spec)) == expected
            trace = emitter()
            @test observed(() -> validate_spec(spec; trace)) == expected
            @test taken(trace, "julia_frontend:validate_spec:function_registry", false)
        end
    end

    @testset "valid ASCII spellings retain metadata and runtime: $(role.name), $value" for role in ROLES, value in ("v", "_Id9", "Value_2")
        source = replace(SOURCES[role.family], Regex("\\b" * role.atom * "\\b") => value)
        spec = parse_spec_with_staged_user_function_definitions(source)
        @test stored_identifier(only(spec.functions), role) == value
        @test validate_spec(spec) === nothing
        trace = emitter()
        @test observed(() -> validate_spec(spec; trace)) == Dict{String,Any}("returned" => true)
        @test taken(trace, "julia_frontend:validate_spec:function_registry", true)
        restored = from_json(SpecFile, JSON3.read(JSON3.write(to_json(spec)), Dict{String,Any}))
        @test stored_identifier(only(restored.functions), role) == value
        for input_spec in (spec, restored)
            compiled = compile_spec(input_spec)
            @test runtime_execute(LinkedSpecRuntimeEngine(compiled), "xx").value == "x"
        end
    end
end

end # module
