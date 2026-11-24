# Reuse exact native post-AST tests without executing emitted-carrier groups.
# Run through tools/run_julia_project_data.sh; all output goes to stdout/stderr.
using Test

const STAGED_NATIVE_LABELS = Set([
    "caller-frozen registry resolves and narrows without ambient authority",
    "job, cache, and typed current-depth order identities are exact",
    "all result and failure policies stitch detached values atomically",
    "complete-depth preflight, sibling isolation, and cache lifecycle are exact",
    "invalid depths reject before publication and returned markers stay inert",
    "plain-result detachment is finite, acyclic, and node-bounded",
    "recursive breadth-first authority shares exact lineage and resources",
    "recursive denials never reset lineage or cumulative ceilings",
    "recursive safe points and source projection stay ephemeral and bounded",
])
# These exact shared expressions feed the deferred frontend/carrier assertions.
const STAGED_DEFERRED_SETUP = [Meta.parse(source) for source in [
    "(parsed, compiled) = _julia_staged_enrichment_compile(JULIA_STAGED_ENRICHMENT_AUTHORED_SOURCE)",
    "payload = only(action_payloads(compiled_rule(compiled, \"Top\")))",
    "compiled_action = to_json(payload.action_ast)",
    "generic_calls = [object for object in _julia_staged_enrichment_objects_with_kind(compiled_action, \"call\") if get(object, \"name\", nothing) == \"parse_job\"]",
    "marker_nodes = _julia_staged_enrichment_objects_with_kind(compiled_action, \"staged_parse_job_marker\")",
]]
const STAGED_NATIVE_ROOTS = Ref(0)

is_staged_testset(expression) = expression isa Expr &&
    expression.head == :macrocall && expression.args[1] == Symbol("@testset")

function select_staged_native(expression)
    is_staged_testset(expression) || return expression
    expression.args[3] == "Admitted Julia staged-AST enrichment" ||
        error("unexpected top-level staged testset")
    STAGED_NATIVE_ROOTS[] += 1
    STAGED_NATIVE_ROOTS[] == 1 || error("duplicate staged consumer root")
    body = expression.args[end]
    body isa Expr && body.head == :block || error("unexpected staged testset body")
    selected = Any[]
    found = Set{String}()
    deferred_setup = Set{Int}()
    for child in body.args
        if child isa LineNumberNode
            push!(selected, child)
        elseif is_staged_testset(child)
            label = child.args[3]
            if label in STAGED_NATIVE_LABELS
                label in found && error("duplicate native testset: $label")
                push!(found, label)
                push!(selected, child)
            end
        else
            index = findfirst(expected ->
                Base.remove_linenums!(deepcopy(child)) == expected,
                STAGED_DEFERRED_SETUP)
            index === nothing && error("unclassified setup in staged consumer root")
            index in deferred_setup && error("duplicate deferred setup")
            push!(deferred_setup, index)
        end
    end
    found == STAGED_NATIVE_LABELS || error("native testset inventory changed")
    length(deferred_setup) == length(STAGED_DEFERRED_SETUP) ||
        error("deferred setup inventory changed")
    result = deepcopy(expression)
    result.args[3] = "Focused Julia native staged-AST compatibility"
    result.args[end] = Expr(:block, selected...)
    println("Selected exactly $(length(found)) original native testsets; carrier groups deferred")
    return result
end

Base.include(select_staged_native, Main, normpath(joinpath(@__DIR__, "..", "julia",
    "test", "staged_ast_enrichment_contract_test.jl")))
STAGED_NATIVE_ROOTS[] == 1 || error("staged consumer root was not selected")
