import 'dart:convert';
import 'dart:io';

import 'package:linkedspec_dart/src/runtime/source_location.dart';
import 'package:linkedspec_dart/src/runtime/staged_parse_job.dart';
import 'package:test/test.dart';

typedef JsonObject = Map<String, Object?>;
JsonObject object(Object? value) => (value! as Map).cast<String, Object?>();

void main() {
  final fixture = object(
    jsonDecode(
      File(
        '../tests/fixtures/staged_provenance_type_cases.json',
      ).readAsStringSync(),
    ),
  );
  for (final value in fixture['cases']! as List) {
    final row = object(value);
    test(row['id']! as String, () {
      final record = object(row['record']);
      final original = jsonEncode(record);
      final authority = SourceAuthority(
        sources: object(row['sources']).cast<String, String>(),
      );
      if (row['accepted'] == true) {
        final result = validateAndMaterializeStagedProvenance(
          authority: authority,
          record: record,
          origin: fixture['origin']! as String,
        );
        expect(result, {'text': row['text'], 'provenance': record});
        final detached = object(result['provenance']);
        expect(identical(detached, record), isFalse);
        detached['kind'] = 'caller-mutation';
      } else {
        expect(
          () => validateAndMaterializeStagedProvenance(
            authority: authority,
            record: record,
            origin: fixture['origin']! as String,
          ),
          throwsA(
            isA<StagedParseJobDeclarationException>()
                .having((error) => error.toJson(), 'diagnostic', {
                  'code': 'staged_source_provenance_invalid',
                  'phase': 'declare',
                  'origin': fixture['origin'],
                  'source_id': row['error_source_id'],
                  'provenance': row['error_provenance'],
                }),
          ),
        );
      }
      expect(
        jsonEncode(record),
        original,
        reason: 'caller input stays unchanged',
      );
    });
  }
}
