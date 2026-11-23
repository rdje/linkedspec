import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/linkedspec_dart.dart';
import 'package:test/test.dart';

SpecFile restore(SpecFile spec) => SpecFile.fromJson(
  (jsonDecode(jsonEncode(spec.toJson())) as Map).cast<String, Object?>(),
);

String sourceFor(String action) =>
    'Top::\n /x/ -> Top { result = 0; $action; return(result) }\n';

Iterable<({bool generated, Object? Function() execute})> consumers(
  SpecFile spec,
) sync* {
  for (final candidate in [spec, restore(spec)]) {
    final compiled = compileSpec(candidate);
    yield (
      generated: false,
      execute: () => LinkedSpecRuntimeEngine(compiled).execute('x').value,
    );
    yield (
      generated: true,
      execute: () => executeGeneratedParserV2(
        compiled,
        buildGeneratedRulePlan(compiled),
        'x',
        candidate.sourceId,
      ),
    );
  }
}

void assertValue(String source, Object? expected) {
  for (final consumer in consumers(parseSpec(source))) {
    expect(consumer.execute(), expected);
  }
}

void main() {
  final fixture =
      jsonDecode(
            File(
              'test/fixtures/attached_switch_contract.json',
            ).readAsStringSync(),
          )
          as Map;
  for (final raw in fixture['cases'] as List) {
    final row = raw as Map;
    final action = row['action'] as String;
    test('complete attached switch ${row['id']}', () {
      if (row['reject'] case final Map<Object?, Object?> rejected) {
        expect(
          () => parseActionBlock(action),
          throwsA(
            isA<ActionParseException>()
                .having((e) => e.code, 'code', rejected['code'])
                .having(
                  (e) => [e.sourceSpan.start, e.sourceSpan.end],
                  'span',
                  rejected['span'],
                )
                .having(
                  (e) => (e.toJson()['source_span'] as Map)['unit'],
                  'unit',
                  rejected['span_unit'],
                ),
          ),
        );
        final rejection = throwsA(
          predicate<Object>(
            (error) => error.toString().contains(rejected['code'] as String),
          ),
        );
        expect(() => compileSpec(parseSpec(sourceFor(action))), rejection);
        // A caller-constructed SpecFile and its JSON reconstruction must not
        // bypass source validation just because they avoid the source collector.
        final programmatic = SpecFile(
          rules: [
            Rule(
              header: const RuleHeader(
                label: 'Top',
                isTop: true,
                mode: RuleMode.defaultMode,
                rest: '',
                line: 1,
              ),
              body: [
                BodyElement(
                  kind: CodeBlockBodyElementKind(lifecycle: 'I', code: action),
                  line: 2,
                  source: action,
                ),
              ],
            ),
          ],
        );
        for (final spec in [programmatic, restore(programmatic)]) {
          expect(() => compileSpec(spec), rejection);
        }
        return;
      }
      final diagnostics = resolveActionBlockContracts(parseActionBlock(action))
          .diagnostics
          .map(
            (d) => {
              'code': d.code,
              'span': [d.sourceSpan.start, d.sourceSpan.end],
              'span_unit': 'utf16',
            },
          )
          .toList();
      expect(diagnostics, row['diagnostics']);
      for (final consumer in consumers(parseSpec(sourceFor(action)))) {
        final execute = consumer.execute;
        if (row['runtime_error'] case final Map<Object?, Object?> error) {
          if (consumer.generated) {
            expect(
              execute,
              throwsA(
                isA<GeneratedSourceException>()
                    .having(
                      (e) => e.code,
                      'wrapper code',
                      GeneratedSourceCode.generatedExecutionFailed,
                    )
                    .having(
                      (e) => e.detail,
                      'underlying error',
                      'RuntimeInterpreterException: ${error['code']} name="${error['name']}" rule_label="Top"',
                    ),
              ),
            );
          } else {
            expect(
              execute,
              throwsA(
                isA<RuntimeInterpreterException>()
                    .having((e) => e.diagnostic?.code, 'code', error['code'])
                    .having((e) => e.diagnostic?.name, 'name', error['name']),
              ),
            );
          }
        } else {
          expect(execute(), row['value']);
        }
      }
    });
  }

  test('selector once, statement order and lazy later case expressions', () {
    assertValue(
      r'''Top::
 /x/ -> Top {
   selector = 0; probe = 0; log = "";
   switch(selector = num_add(selector, 1)) {
     probe = 1;
     case(num_add(probe, 0)) { log = cat(log, "a") }
     log = cat(log, "b");
     case(probe = 99) { log = "bad" }
     default { log = "bad-default" }
   };
   return([selector, probe, log])
 }
''',
      [1, 1, 'ab'],
    );
  });

  test('fallback and empty branches retain following ordinary statements', () {
    for (final action in [
      'switch(0) { case(1) { result = 1 } default { result = 9 }; result = 8 }',
      'switch(0) { default { result = 9 } case(1) { result = 1 }; result = 8 }',
      'switch(1) { case(1) {}; result = 8; default { result = 9 } }',
      'switch(1) { case(1); result = 7; endcase(); result = 8; default { result = 9 } }',
    ]) {
      assertValue(sourceFor(action), 8);
    }
  });

  test(
    'value block returns remain local and marker nesting remains intact',
    () {
      assertValue(
        r'''Top:: /x/ E {
      local = { switch(1) { case(1); if(true); switch(2);
        case(2); return(7); default; return(9); endswitch(); endif();
        default { return(10) } }; return(11) };
      return([local, "outer"])
    }''',
        [7, 'outer'],
      );
    },
  );

  test('deferred callable bodies do not become eager dependencies', () {
    const action =
        'switch(1) { case(1) { cb = {|| return(missing()) }; result = 7 } }';
    expect(
      resolveActionBlockContracts(parseActionBlock(action)).diagnostics,
      isEmpty,
    );
    assertValue(sourceFor(action), 7);
    assertValue(
      'Top:: /x/ E { local = with(1) { switch(value) { '
      'case(1) { return(7) } default { return(9) } }; return(11) }; '
      'return([local, "outer"]) }',
      [7, 'outer'],
    );
  });

  test('body stays authoritative over a caller supplied branch projection', () {
    final compiled = compileSpec(
      parseSpec(
        'Top:: I { result = 0; '
        'switch(1) { case(1) { result = 7 }; result = 8 }; return(result) } /x/',
      ),
    );
    final statements = compiled
        .rule('Top')!
        .lifecycleActionPayloads
        .single
        .actionAst
        .statements;
    final original = statements[1].expr as ActionControlSwitchExpr;
    final fake =
        parseActionExpression('switch(1) { case(1) { mystery_probe(1) } }')
            as ActionControlSwitchExpr;
    final poisoned = ActionControlSwitchExpr(
      source: 'projection must not replace the body',
      sourceSpan: original.sourceSpan,
      keyword: original.keyword,
      canonicalKeyword: original.canonicalKeyword,
      sourceExpr: original.sourceExpr,
      args: original.args,
      body: original.body,
      bodySourceSpan: original.bodySourceSpan,
      cases: fake.cases,
    );
    expect(resolveActionExpressionContracts(poisoned).diagnostics, isEmpty);
    statements[1] = ActionStatement(
      source: statements[1].source,
      sourceSpan: statements[1].sourceSpan,
      expr: poisoned,
    );
    expect(LinkedSpecRuntimeEngine(compiled).execute('x').value, 8);
  });

  test(
    'caller-constructed duplicate body rejects before selector evaluation',
    () {
      final compiled = compileSpec(
        parseSpec(
          'Top:: I { result = 0; '
          'switch(1) { default { result = 9 } }; return(result) } /x/',
        ),
      );
      final statements = compiled
          .rule('Top')!
          .lifecycleActionPayloads
          .single
          .actionAst
          .statements;
      final original = statements[1].expr as ActionControlSwitchExpr;
      final body = original.body!;
      final invalidBody = ActionBlock(
        source: body.source,
        sourceSpan: body.sourceSpan,
        statements: [...body.statements, ...body.statements],
      );
      final poisoned = ActionControlSwitchExpr(
        source: original.source,
        sourceSpan: original.sourceSpan,
        keyword: original.keyword,
        canonicalKeyword: original.canonicalKeyword,
        sourceExpr: parseActionExpression('mystery_probe(1)'),
        args: original.args,
        body: invalidBody,
        cases: original.cases,
        defaultCase: original.defaultCase,
      );
      expect(
        resolveActionExpressionContracts(
          poisoned,
        ).diagnostics.map((d) => d.code),
        contains('duplicate_switch_default'),
      );
      statements[1] = ActionStatement(
        source: statements[1].source,
        sourceSpan: statements[1].sourceSpan,
        expr: poisoned,
      );
      expect(
        () => LinkedSpecRuntimeEngine(compiled).execute('x'),
        throwsA(
          isA<RuntimeInterpreterException>().having(
            (e) => e.message,
            'structural failure precedes missing selector helper',
            startsWith('duplicate_switch_default:'),
          ),
        ),
      );
    },
  );

  test(
    'malformed branch headers and unfinished nested marker switches reject',
    () {
      for (final action in [
        'switch(1) { case(1, 2) { result = 7 } }',
        'switch(1) { default(1) { result = 9 } }',
        'switch(1) { case(1); switch(2); case(2); result = 7 }',
      ]) {
        expect(
          () => parseActionBlock(action),
          throwsA(
            isA<ActionParseException>().having(
              (e) => e.code,
              'code',
              'invalid_switch_branch',
            ),
          ),
        );
      }
    },
  );

  test('nested literal parse errors retain scalar coordinates', () {
    const source =
        'cb = {|| switch("😀") { default { return(1) }; default { return(2) } } }';
    final start = source.indexOf('default', source.indexOf('default') + 1);
    expect(
      () => parseActionBlock(source),
      throwsA(
        isA<ActionParseException>()
            .having((e) => e.code, 'code', 'duplicate_switch_default')
            .having(
              (e) => e.sourceSpan.start,
              'scalar offset',
              source.substring(0, start).runes.length,
            ),
      ),
    );
  });

  test(
    'normal CLI and independent emitted modules retain complete switches',
    () async {
      final source = sourceFor(
        'switch(1) { result = 3; case(1); result = 7; '
        'endcase(); result = 8; default { result = 9 } }',
      );
      final parent = Directory(
        '${Directory.current.parent.path}/.linkedspec-data/scratch',
      )..createSync(recursive: true);
      final scratch = parent.createTempSync('dart-attached-switch-');
      try {
        final input = File('${scratch.path}/switch.spec')
          ..writeAsStringSync(source);
        Future<ProcessResult> cli(
          List<String> arguments,
        ) => Process.run(Platform.resolvedExecutable, [
          '--packages=${Directory.current.path}/.dart_tool/package_config.json',
          'bin/linkedspec_dart.dart',
          ...arguments,
        ]);
        final normal = await cli(['--spec-file', input.path, '--input', 'x']);
        expect(
          normal.exitCode,
          0,
          reason: '${normal.stdout}\n${normal.stderr}',
        );
        expect(jsonDecode((normal.stdout as String).trim()), 8);
        final bad = await cli([
          '--inline-spec',
          sourceFor('switch(1) { default {} default {} }'),
          '--input',
          'x',
        ]);
        expect(bad.exitCode, 1);
        expect(bad.stdout, '');
        expect(bad.stderr, contains('parser compilation failed'));
        for (final (name, action) in [
          (
            'mixed',
            'switch(1) { case(1); result = 7; endcase(); result = 8; default { result = 9 } }',
          ),
          (
            'fallback',
            'switch(0) { case(1) { result = 5 } default { result = 42 } }',
          ),
        ]) {
          File('${scratch.path}/$name.dart').writeAsStringSync(
            emitDartSourceV2(
              compileSpec(parseSpec(sourceFor(action))),
              '$name.spec',
            ),
          );
        }
        final mixedFixture =
            jsonDecode(
                  File(
                    'test/fixtures/mixed_value_control_contract.json',
                  ).readAsStringSync(),
                )
                as Map;
        final mixedCases = mixedFixture['cases'] as List;
        final failures = mixedFixture['failures'] as List;
        final driver = StringBuffer(
          "import 'dart:convert';\n"
          "import 'package:linkedspec_dart/linkedspec_dart.dart';\n"
          "import 'mixed.dart' as mixed;\n"
          "import 'fallback.dart' as fallback;\n",
        );
        for (var i = 0; i < mixedCases.length; i++) {
          final row = mixedCases[i] as Map;
          File('${scratch.path}/control_$i.dart').writeAsStringSync(
            emitDartSourceV2(
              compileSpec(
                parseSpecWithStagedUserFunctionDefinitions(
                  row['source'] as String,
                ),
              ),
              'control_$i.spec',
            ),
          );
          driver.writeln("import 'control_$i.dart' as c$i;");
        }
        for (var i = 0; i < failures.length; i++) {
          final row = failures[i] as Map;
          File('${scratch.path}/fault_$i.dart').writeAsStringSync(
            emitDartSourceV2(
              compileSpec(parseSpec(row['source'] as String)),
              'fault_$i.spec',
            ),
          );
          driver.writeln("import 'fault_$i.dart' as f$i;");
        }
        final mixedSource =
            (mixedCases.singleWhere(
                      (row) => (row as Map)['id'] == 'marker_if_attached_else',
                    )
                    as Map)['source']
                as String;
        input.writeAsStringSync(mixedSource);
        final mixedCli = await cli(['--spec-file', input.path, '--input', 'x']);
        expect(
          mixedCli.exitCode,
          0,
          reason: '${mixedCli.stdout}\n${mixedCli.stderr}',
        );
        expect(jsonDecode((mixedCli.stdout as String).trim()), [
          'continued',
          'local',
        ]);
        expect(mixedCli.stderr, '');
        input.writeAsStringSync((failures.first as Map)['source'] as String);
        final failedCli = await cli([
          '--spec-file',
          input.path,
          '--input',
          'x',
        ]);
        expect(failedCli.exitCode, 1);
        expect(failedCli.stdout, '');
        expect(failedCli.stderr, 'linkedspec: parser invocation failed\n');
        driver.writeln('void main() { final failures = <Object?>[];');
        for (var i = 0; i < failures.length; i++) {
          driver.writeln(
            "try { f$i.execute('x'); throw StateError('expected failure'); } "
            "on GeneratedSourceException catch (error) { failures.add({"
            "'id':${jsonEncode((failures[i] as Map)['id'])}, 'code':error.code.wireName, "
            "'detail':error.detail, 'later':f$i.execute('y')}); }",
          );
        }
        driver.writeln(
          "print(jsonEncode({'legacy':[mixed.execute('x'),fallback.execute('x'),"
          "mixed.execute('x'),fallback.execute('x')], 'mixed':[",
        );
        for (var attempt = 0; attempt < 2; attempt++) {
          for (var i = 0; i < mixedCases.length; i++) {
            driver.writeln("c$i.execute('x'),");
          }
        }
        driver.writeln("], 'failures':failures})); }");
        File('${scratch.path}/main.dart').writeAsStringSync(driver.toString());
        final emitted = await Process.run(Platform.resolvedExecutable, [
          '--packages=${Directory.current.path}/.dart_tool/package_config.json',
          '${scratch.path}/main.dart',
        ]);
        expect(
          emitted.exitCode,
          0,
          reason: '${emitted.stdout}\n${emitted.stderr}',
        );
        expect(emitted.stderr, '');
        final report = jsonDecode((emitted.stdout as String).trim()) as Map;
        expect(report['legacy'], [8, 42, 8, 42]);
        expect(report['mixed'], [
          for (var attempt = 0; attempt < 2; attempt++)
            for (final row in mixedCases) (row as Map)['value'],
        ]);
        final errors = report['failures'] as List;
        expect(errors.length, failures.length);
        for (var i = 0; i < failures.length; i++) {
          final expected = failures[i] as Map;
          final error = errors[i] as Map;
          expect(error['id'], expected['id']);
          expect(
            error['code'],
            GeneratedSourceCode.generatedExecutionFailed.wireName,
          );
          expect(error['detail'], contains(expected['message'] as String));
          expect(error['later'], expected['healthy_value']);
        }
      } finally {
        scratch.deleteSync(recursive: true);
      }
    },
  );
}
