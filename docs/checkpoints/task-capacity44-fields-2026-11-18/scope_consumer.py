"""Use the canonical coverage recipe's actual task-node and Scope expressions."""
import re


def scopes(image, card):
    lines = card.decode().splitlines()
    node_lines = [line for line in lines if line.startswith('nodes={m[1]:m[0] for m in re.finditer(')]
    scope_lines = [line.strip() for line in lines if line.startswith(' scope=re.search(')]
    assert len(node_lines) == len(scope_lines) == 1, 'one canonical coverage parser'
    namespace = dict(re=re, text=image.decode())
    exec(compile(node_lines[0], 'canonical-coverage-node-expression', 'exec'), namespace)
    result = {}
    for index in range(1, 144):
        key = 'CONFORMANCE-SOURCE-READING.1.' + str(index)
        namespace['node'] = namespace['nodes'][key]
        exec(compile(scope_lines[0], 'canonical-coverage-scope-expression', 'exec'), namespace)
        result[key] = namespace['scope']
    return result
