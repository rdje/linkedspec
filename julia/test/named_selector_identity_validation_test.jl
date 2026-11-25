module JuliaNamedSelectorIdentityValidation

using LinkedSpecJulia, JSON3, Test

const FIRST = "Top::\n -> Child[head] { return(match_text()) }\n\nChild::\n /a/\n head=/b/\n"
const SECOND = "Top::\n -> Child[head] { return(match_text()) }\n\nChild::\n head=/b/\n /a/\n"
const ALL_NAMED = "Top::\n -> Child[head] { return(match_text()) }\n\nChild::\n tail=/a/\n head=/b/\n"
const UNICODE = "Top::\n -> Child[é] { return(match_text()) }\n\nChild::\n /a/\n é=/b/\n e\u0301=/c/\n"
const UNICODE_DIGITS = "Top::\n -> Child[١] { return(match_text()) }\n\nChild::\n /a/\n ١=/b/\n"

function with_target(source, target)
    parsed = parse_spec(source; source_id = "named-selector.spec")
    changed = 0
    rules = Rule[]
    for rule in parsed.rules
        body = BodyElement[]
        for element in rule.body
            kind = element.kind
            if kind isa ActionEdgeBodyElementKind
                changed += 1
                replacement = ActionEdgeBodyElementKind(
                    targets = [target], code = kind.code, fluent_chain = kind.fluent_chain,
                )
                push!(body, BodyElement(replacement, element.source, element.line))
            else
                push!(body, element)
            end
        end
        push!(rules, Rule(; header = rule.header, body))
    end
    @test changed == 1
    return SpecFile(; source_id = parsed.source_id, functions = parsed.functions, rules)
end

raw_json(spec) = JSON3.read(JSON3.write(to_json(spec)), Dict{String,Any})
target_json(raw) = only(raw["rules"][1]["body"][1]["kind"]["targets"])

function round_trip(spec; omit = String[])
    raw = raw_json(spec)
    target = target_json(raw)
    for key in omit
        delete!(target, key)
    end
    return from_json(SpecFile, raw)
end

function diagnostic(operation)
    try
        result = operation()
        return Dict{String,Any}("returned" => string(typeof(result)))
    catch failure
        if failure isa SpecValidationException
            return Dict{String,Any}("class" => "SpecValidationException", "diagnostic" => to_json(failure.diagnostic))
        end
        return Dict{String,Any}("unexpected_error" => string(typeof(failure)))
    end
end

function expect_compiled(compiled, authored, index, slot, matched)
    @test validate_compiled_regex_slot_identities(compiled) === nothing
    rule = compiled.rules_by_label["Top"]
    edge = only(rule.action_edges)
    @test edge.child_regex_index == index
    @test only(edge.targets).index == index
    @test only(edge.targets).label == "Child"
    @test isequal(edge.target_slot_id, slot)
    @test to_descriptor_json(rule)["meta"]["resolved_slot_edges"] == [Dict{String,Any}(
        "selector_kind" => authored.selector_kind,
        "authored_selector" => authored.authored_selector,
        "target_rule" => "Child", "regex_index" => index, "target_slot_id" => slot,
    )]
    engine = LinkedSpecRuntimeEngine(compiled)
    for input in ("a", "b", "c")
        expected = input == matched ? matched : nothing
        @test isequal(runtime_execute(engine, input).value, expected)
    end
end

@testset "Named selectors require exact identities" begin
    rejected = [
        ("null anonymous first", FIRST, nothing),
        ("null anonymous second", SECOND, nothing),
        ("null all named", ALL_NAMED, nothing),
        ("number", FIRST, 0),
        ("empty", FIRST, ""),
        ("whitespace", FIRST, " head "),
        ("ASCII digits", FIRST, "1"),
        ("case mismatch", FIRST, "HEAD"),
        ("unknown Unicode name", UNICODE, "É"),
    ]
    for (name, source, authored) in rejected, reconstructed in (false, true)
        @testset "$name; JSON=$reconstructed" begin
            native = with_target(source, EdgeTarget(
                label = "Child", selector_kind = "named", authored_selector = authored,
            ))
            spec = reconstructed ? round_trip(native) : native
            before = JSON3.write(to_json(spec))
            expected = Dict{String,Any}(
                "class" => "SpecValidationException",
                "diagnostic" => Dict{String,Any}(
                    "code" => "regex_slot_unknown_name", "stage" => "resolve_selector",
                    "message" => "rule 'Top' references unknown regex slot '$authored' in rule 'Child'",
                    "fields" => Dict{String,Any}(
                        "authored_selector" => authored, "line" => 2,
                        "rule_label" => "Top", "source_id" => "named-selector.spec",
                        "target_rule" => "Child",
                    ),
                ),
            )
            for operation in (
                () -> validate_spec(spec),
                () -> compile_spec(spec),
                () -> compile_spec(spec; validate_source = false),
            )
                @test diagnostic(operation) == expected
            end
            @test JSON3.write(to_json(spec)) == before
        end
    end

    accepted = [
        ("named head", FIRST, EdgeTarget(label = "Child", selector_kind = "named", authored_selector = "head"), 1, "head", "b"),
        ("numeric one", FIRST, EdgeTarget(label = "Child", selector_kind = "numeric", authored_selector = 1, index = 1), 1, "head", "b"),
        ("unindexed", FIRST, EdgeTarget(label = "Child"), 0, nothing, "a"),
        ("numeric null provenance", FIRST, EdgeTarget(label = "Child", selector_kind = "numeric", index = 1), 1, "head", "b"),
        ("unindexed text provenance", FIRST, EdgeTarget(label = "Child", authored_selector = "head"), 0, nothing, "a"),
        ("legacy nonzero index", FIRST, EdgeTarget(label = "Child", index = 1), 1, "head", "b"),
        ("named stale index", FIRST, EdgeTarget(label = "Child", selector_kind = "named", authored_selector = "head", index = 999), 1, "head", "b"),
        ("numeric opaque provenance", FIRST, EdgeTarget(label = "Child", selector_kind = "numeric", authored_selector = 0, index = 1), 1, "head", "b"),
        ("named reordered", SECOND, EdgeTarget(label = "Child", selector_kind = "named", authored_selector = "head"), 0, "head", "b"),
        ("Unicode composed", UNICODE, EdgeTarget(label = "Child", selector_kind = "named", authored_selector = "é"), 1, "é", "b"),
        ("Unicode decomposed", UNICODE, EdgeTarget(label = "Child", selector_kind = "named", authored_selector = "e\u0301"), 2, "e\u0301", "c"),
        ("Unicode digits", UNICODE_DIGITS, EdgeTarget(label = "Child", selector_kind = "named", authored_selector = "١"), 1, "١", "b"),
    ]
    for (name, source, target, index, slot, matched) in accepted, reconstructed in (false, true)
        @testset "$name; JSON=$reconstructed" begin
            native = with_target(source, target)
            spec = reconstructed ? round_trip(native) : native
            before = JSON3.write(to_json(spec))
            @test validate_spec(spec) === nothing
            for checked in (true, false)
                expect_compiled(compile_spec(spec; validate_source = checked), target, index, slot, matched)
            end
            @test JSON3.write(to_json(spec)) == before
        end
    end

    for kind in ("numeric", "unindexed")
        @testset "omitted historical fields: $kind" begin
            target = EdgeTarget(label = "Child", index = 1, selector_kind = kind)
            omit = kind == "unindexed" ? ["selector_kind", "authored_selector"] : ["authored_selector"]
            spec = round_trip(with_target(FIRST, target); omit)
            @test validate_spec(spec) === nothing
            for checked in (true, false)
                expect_compiled(compile_spec(spec; validate_source = checked), target, 1, "head", "b")
            end
        end
    end

    @testset "existing constructor and JSON type boundaries" begin
        for authored in (true, Any[], Dict{String,Any}())
            @test_throws ArgumentError EdgeTarget(label = "Child", selector_kind = "named", authored_selector = authored)
            raw = raw_json(with_target(FIRST, EdgeTarget(label = "Child", selector_kind = "named", authored_selector = "head")))
            target_json(raw)["authored_selector"] = authored
            @test_throws SpecAstException from_json(SpecFile, JSON3.read(JSON3.write(raw), Dict{String,Any}))
        end
    end
end

end # module
