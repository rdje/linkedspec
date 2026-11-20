import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/src/cli/primary_cli.dart';
import 'package:test/test.dart';

const _source = 'Top::\n /x/ -> Done { return("trace") }\n\nDone::\n /x/\n';

List<String> _arguments(String level, {String mode = 'route'}) => [
  '--inline-spec',
  _source,
  '--input',
  'x',
  '--trace',
  level,
  '--trace-file',
  'trace.log',
  '--trace-mode',
  mode,
  '--trace-reset',
];

void main() {
  final repository = Directory.current.parent.absolute;
  final command = File('${Directory.current.path}/bin/linkedspec_dart.dart');
  final packages = File(
    '${Directory.current.path}/.dart_tool/package_config.json',
  );

  for (final (level, equivalent) in [
    ('-9223372036854775809', 'none'),
    ('-9223372036854775808', 'none'),
    ('9223372036854775807', 'debug'),
    ('9223372036854775808', 'debug'),
    ('9'.padLeft(1000, '9'), 'debug'),
    ('-9'.padRight(1000, '9'), 'none'),
    ('250'.padLeft(1000, '0'), 'medium'),
    ('-0', 'none'),
    ('0', 'none'),
    ('99', 'none'),
    ('100', 'low'),
    ('199', 'low'),
    ('200', 'medium'),
    ('299', 'medium'),
    ('300', 'high'),
    ('399', 'high'),
    ('400', 'full'),
    ('499', 'full'),
    ('500', 'debug'),
    ('501', 'debug'),
    ('MED', 'medium'),
    ('verbose', 'debug'),
  ]) {
    final label = level.length > 40
        ? '${level.substring(0, 2)}... (${level.length} characters)'
        : level;
    test('adapter trace $label equals $equivalent before reset', () {
      final scratch = Directory.systemTemp.createTempSync('dart-trace-level-');
      try {
        final file = File('${scratch.path}/trace.log');
        file.writeAsStringSync('sentinel\n');
        final expected = runLinkedSpecDartPrimaryCli(
          _arguments(equivalent),
          workingDirectory: scratch,
          repositoryRoot: repository,
        );
        final expectedFile = file.readAsBytesSync();
        file.writeAsStringSync('sentinel\n');
        final actual = runLinkedSpecDartPrimaryCli(
          _arguments(level),
          workingDirectory: scratch,
          repositoryRoot: repository,
        );
        expect(actual.exitCode, 0);
        expect(actual.stdoutBytes, utf8.encode('"trace"\n'));
        expect(actual.stderrBytes, isEmpty);
        expect(actual.stdoutBytes, expected.stdoutBytes);
        expect(file.readAsBytesSync(), expectedFile);
        expect(file.readAsStringSync(), isNot(contains('sentinel')));
      } finally {
        scratch.deleteSync(recursive: true);
      }
    });
  }

  test('invalid trace configuration and help preserve the selected file', () {
    final scratch = Directory.systemTemp.createTempSync('dart-trace-invalid-');
    try {
      final file = File('${scratch.path}/trace.log');
      for (final invalid in [
        '',
        '+100',
        '1.0',
        '1e3',
        '0x64',
        '-',
        'loud',
        ' 100',
        '100 ',
        '100\n',
        '１００',
      ]) {
        file.writeAsStringSync('sentinel\n');
        final output = runLinkedSpecDartPrimaryCli(
          _arguments(invalid),
          workingDirectory: scratch,
          repositoryRoot: repository,
        );
        expect(output.exitCode, 2, reason: jsonEncode(invalid));
        expect(output.stdoutBytes, isEmpty);
        expect(
          utf8.decode(output.stderrBytes),
          startsWith('linkedspec: --trace'),
        );
        expect(file.readAsStringSync(), 'sentinel\n');
      }
      for (final suffix in [
        ['--trace-mode', 'invalid'],
        ['--help'],
      ]) {
        file.writeAsStringSync('sentinel\n');
        final output = runLinkedSpecDartPrimaryCli(
          [..._arguments('9223372036854775808'), ...suffix],
          workingDirectory: scratch,
          repositoryRoot: repository,
        );
        expect(output.exitCode, suffix.first == '--help' ? 0 : 2);
        expect(file.readAsStringSync(), 'sentinel\n');
      }
    } finally {
      scratch.deleteSync(recursive: true);
    }
  });

  for (final posix in [false, true]) {
    test('file CLI trace overflow and phase controls (POSIX=$posix)', () async {
      final scratch = Directory.systemTemp.createTempSync(
        'dart-trace-process-',
      );
      try {
        File('${scratch.path}/source.spec').writeAsStringSync(_source);
        File('${scratch.path}/input.txt').writeAsStringSync('x');
        final file = File('${scratch.path}/trace.log');
        final environment = Map<String, String>.of(Platform.environment)
          ..remove('POSIXLY_CORRECT');
        if (posix) environment['POSIXLY_CORRECT'] = '1';
        Future<ProcessResult> run(List<String> arguments) => Process.run(
          Platform.resolvedExecutable,
          ['--packages=${packages.path}', command.path, ...arguments],
          workingDirectory: scratch.path,
          environment: environment,
          includeParentEnvironment: false,
          stdoutEncoding: null,
          stderrEncoding: null,
        );
        final normal = [
          '--spec-file',
          'source.spec',
          '--input-file',
          'input.txt',
          '--trace-file',
          'trace.log',
          '--trace-reset',
        ];
        for (final (level, equivalent) in [
          ('9223372036854775808', 'debug'),
          ('-9223372036854775809', 'none'),
        ]) {
          file.writeAsStringSync('sentinel\n');
          final expected = await run([...normal, '--trace', equivalent]);
          final expectedFile = file.readAsBytesSync();
          file.writeAsStringSync('sentinel\n');
          final actual = await run([...normal, '--trace=$level']);
          expect(
            actual.exitCode,
            0,
            reason: utf8.decode(actual.stderr as List<int>),
          );
          expect(actual.stdout, utf8.encode('"trace"\n'));
          expect(actual.stderr, isEmpty);
          expect(actual.stdout, expected.stdout);
          expect(file.readAsBytesSync(), expectedFile);
        }
        for (final (extra, status, heading, event) in [
          (
            ['--spec-file', 'missing.spec'],
            1,
            'parser compilation failed',
            'compile:error',
          ),
          (
            ['--input-file', 'missing.txt'],
            1,
            'input load failed',
            'input:error',
          ),
          (
            ['--top-rule', 'Missing'],
            1,
            'parser invocation failed',
            'invoke:error',
          ),
          (['--trace-mode', 'invalid'], 2, '--trace-mode must be', ''),
          (['--trace', 'invalid'], 2, '--trace has an unsupported level', ''),
        ]) {
          file.writeAsStringSync('sentinel\n');
          final output = await run([
            ...normal,
            '--trace',
            '9223372036854775808',
            ...extra,
          ]);
          expect(output.exitCode, status);
          expect(output.stdout, isEmpty);
          expect(
            utf8.decode(output.stderr as List<int>),
            startsWith('linkedspec: $heading'),
          );
          if (status == 2) {
            expect(file.readAsStringSync(), 'sentinel\n');
          } else {
            expect(file.readAsStringSync(), contains(event));
            expect(file.readAsStringSync(), isNot(contains('sentinel')));
          }
        }
      } finally {
        scratch.deleteSync(recursive: true);
      }
    });
  }
}
