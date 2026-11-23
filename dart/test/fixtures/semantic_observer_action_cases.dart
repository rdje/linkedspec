// Authored source inputs for DART-STARTUP-READING.2.8.1; never generated output.
typedef ObserverActionCase = ({
  String id,
  String source,
  List<(String, int)> slots,
});

const _child = 'Child:\n /x/\n E { return("ok") }\n';

const observerActionCases = <ObserverActionCase>[
  (
    id: 'direct',
    source: 'Top::\n /x/\n E { return("ok") }\n',
    slots: [('Top', 1)],
  ),
  (
    id: 'blind',
    source: 'Top::\n => Child\n E { return("ok") }\n$_child',
    slots: [('Child', 1)],
  ),
  (
    id: 'lifecycle_init',
    source: 'Top::\n I { return(call(Child)) }\n$_child',
    slots: [('Child', 1)],
  ),
  (
    id: 'lifecycle_end',
    source: 'Top::\n /(?=x)/\n E { return(call(Child)) }\n$_child',
    slots: [('Top', 0), ('Child', 1)],
  ),
  (
    id: 'action_edge',
    source: 'Top::\n /(?=x)/ -> Top[0] { return(call(Child)) }\n$_child',
    slots: [('Top', 0), ('Child', 1)],
  ),
  (
    id: 'nested_calls',
    source:
        'Top::\n I { return(call(Middle)) }\n'
        'Middle:\n I { return(call(Child)) }\n$_child',
    slots: [('Child', 1)],
  ),
  (
    id: 'attached_if',
    source: 'Top::\n I { if(true) { return(call(Child)) } }\n$_child',
    slots: [('Child', 1)],
  ),
  (
    id: 'attached_while',
    source: 'Top::\n I { while(true) { return(call(Child)) } }\n$_child',
    slots: [('Child', 1)],
  ),
  (
    id: 'bound_callback',
    source:
        'Top::\n I { reader = {|| return(call(Child)) }; '
        'return(reader()) }\n$_child',
    slots: [('Child', 1)],
  ),
  (
    id: 'contextual_callback',
    source:
        'Top::\n I { return(with("unused") { return(call(Child)) }) }\n'
        '$_child',
    slots: [('Child', 1)],
  ),
  (
    id: 'function_argument',
    source:
        'fn identity(value) { return(value) }\n'
        'Top::\n I { return(identity(call(Child))) }\n$_child',
    slots: [('Child', 1)],
  ),
];
