"""Reconcile historical objective evidence without claiming fresh runtime execution.

Run with tools/run_python_project_data.sh. Runtime/test inputs must match the
latest audited milestone or an exact owner-bound source evolution. Historical
hashes and executions stay fixed; current runtime proof is separately owned.
"""

import base64
import gzip
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import subprocess


ROOT = Path(__file__).resolve().parents[2]
PREFIX = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.1.3."
MILESTONES = ("1.2.3", "2.7", "3.5")
RUNTIMES = ("perl", "rust", "dart", "julia", "puc", "luajit")
GOVERNANCE_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.2.2"
COMPOSED_GOVERNANCE_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.2"
PUSH_REPAIR_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.1"
NORMALIZATION_CORRECTION_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.1"
SIGNATURE_REPAIR_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.2.1.3.1"
SIGNATURE_BEFORE = "67af62f7aa6dff39b6c3fd64b15fb5139f691a0a"
SIGNATURE_AFTER = "446fb65fadca2e1bd31fec93bb9de779eb2134d1"
OCCURRENCE_REPAIR_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.6.1"
BOUNDARY_REPAIR_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.2.2.0.1.4.0.1"
BOUNDARY_BEFORE = "da5c8d1f66732f0989cecca745557005fe44e7c1"
BOUNDARY_AFTER = "b2156813fffed53622e640583a46a4ca94186a08"
BOUNDARY_RECURRENCE_OWNER = BOUNDARY_REPAIR_OWNER + ".1"
BOUNDARY_RECURRENCE_AFTER = "d52add3e5e070b243eb3a2a532d061b51994a36a"
COMPILER_MEMBERSHIP_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.2.2.0.2.1"
COMPILER_MEMBERSHIP_RECONCILIATION_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.2.2.0.2.2.0"
COMPILER_MEMBERSHIP_BEFORE = "31395e440a38acec7a6712d470a90a90a6567863"
COMPILER_MEMBERSHIP_AFTER = "af5d19971a1682f6895901fb769ff41b69842672"
CONTRACT_CAPTURE_BEFORE = "2d878478028fc417ac5b7790c016543c18c1f48b"
CONTRACT_CAPTURE_DEPENDENCIES = "be7d70719856e76b7cb5a427ad6061a7109028ea"
CONTRACT_CAPTURE_AFTER = "33e57deee73e27b97e9c21116bc70942f3f33772"
CONTRACT_CAPTURE_OWNERS = ("PERL-PRIVATE-FACTORY-CAPTURE.2.1.0", "PERL-PRIVATE-FACTORY-CAPTURE.2.1.1")
EVALUATED_VALUES_OWNER = 'TYPE-REFERENCE-BOOK.1.2.3'
EVALUATED_VALUES_TABLE = 'tests/language-readiness/evaluated-value-regression-evolution.json'
EVALUATED_VALUES_TABLE_SHA256 = 'ad3bcdbd4615d2c0ecc5c30c692e19c6881a0f2c51cf2367330fe08ad7310030'
EVALUATED_VALUES_BEFORE = 'c053c9dcf24a78cc8b551187f47cdb7aefb03eb3'
SCALAR_NUMERIC_OWNER = 'TYPE-REFERENCE-BOOK.1.2.5'
SCALAR_NUMERIC_TABLE = 'tests/language-readiness/scalar-numeric-regression-evolution.json.gz'
SCALAR_NUMERIC_TABLE_SHA256 = '99e3bd544e304d48b1ae1da780fb749bbf2a02de34875610a881fa1b7d8890f9'
SCALAR_NUMERIC_BEFORE = '203cde3159105cd9d96117015ff2dbbc24796a56'
SCALAR_NUMERIC_MARKER = b'    my $numeric_setup = q{'
DROP_GENERATED_OWNER = 'TYPE-REFERENCE-BOOK.1.2.6'
DROP_GENERATED_TABLE = 'tests/language-readiness/drop-generated-regression-evolution.json.gz'
DROP_GENERATED_TABLE_SHA256 = '939ec5469217ec76501ccc123e15feca956985e8d659ffb08a70f81cac1c299e'
DROP_GENERATED_BEFORE = '9fc95b0bd1167db110e91bf50a8939129485c960'
DROP_GENERATED_MARKER = b'my @__ls_drop_keys = ('
COUNT_FIRST_OWNER = 'TYPE-REFERENCE-BOOK.1.2.10'
COUNT_FIRST_TABLE = 'tests/language-readiness/count-first-regression-evolution.json'
COUNT_FIRST_TABLE_SHA256 = '5169035f3fbab2b0f5a853b902a9c5ec2fba87ae10ab1cc834c3f8dfa9d6e814'
COUNT_FIRST_BEFORE = 'a8bd8620a4e545b3e472561bfea90c656ab69923'
COUNT_FIRST_MARKER = b'ref($__ls_count)'
RUST_SIGNED_OWNER = 'TYPE-REFERENCE-BOOK.1.2.17.3'
RUST_SIGNED_SOURCE = 'rust/linkedspec-runtime/src/engine.rs'
RUST_SIGNED_BEFORE = '5d1c572c2c310f5dd0aa4f62bb07020cf5c416a8483799cd1c85f13ffeb68009'
RUST_SIGNED_AFTER = '0a5a6e7091e2daef5f84942db839829ce98e5a60f62c3d83ce204538c95a5772'
DART_SIGNED_OWNER = 'TYPE-REFERENCE-BOOK.1.2.17.4'
DART_SIGNED_SOURCE = 'dart/lib/src/runtime/interpreter.dart'
DART_SIGNED_ACTIVATION = '4e6ece603bbdf7c77b83a2e8c1f79946e7da0490'
DART_SIGNED_BEFORE = '0af1a72725fb2b3691ce57f97278439c63fbe23a153a490f0d51a3397f4a1e24'
DART_SIGNED_AFTER = '9f0ee7637d28e63592bfcf0968431e17d0465e4f45ef7d6390d896e678971823'
RUST_NUMERIC_OWNER = 'SESSION-STARTUP-READING.55.1'
RUST_NUMERIC_ACTIVATION = 'f0d974aa1b337bbf2ee16e51c0297182e1e94f82'
RUST_NUMERIC_IMAGES = {
    'rust/Cargo.toml': (
        '4f85f31df8b2228a18e44f22e9a9e276f6ca91943becea7f7025b70d564cbe81',
        '4f85f31df8b2228a18e44f22e9a9e276f6ca91943becea7f7025b70d564cbe81',
        '412b4ca6561744edee837a4096961a305de9be391cfbc3e06184ee106d9df7f8'),
    RUST_SIGNED_SOURCE: (
        RUST_SIGNED_BEFORE, RUST_SIGNED_AFTER,
        'b1c327a23ba03a6d345fe13002a2bacc9c5c67580551fd9d135e6c581247b3cf'),
}
RUST_NUMERIC_SUPPORT = {
    'rust/linkedspec-core/src/numeric.rs': '65ad021924defd8dd6a623edf5adc7dcdd43d32fc4dad65460b01944035f8072',
    'rust/linkedspec-core/src/types.rs': '836a7fd0de6fdf1d351283476074a63cb16d1cb7a6c9ca1d3d7428735dac0ced',
    'rust/linkedspec-core/src/lib.rs': 'c2cca39ba3ec0e03606737486361b24d0255566167020f4ebeb0df1469e986a3',
    'rust/linkedspec-runtime/src/spec_parser.rs': 'd25de1bfd0a36de1979049072431e14c3319cf9297899b9f0be56c321a165560',
    'rust/linkedspec-runtime/src/staged_parser_registry.rs': '8fdd3a75fbb411a1783d19201678b4c5df66f9f7198b8b469c475366770b1a89',
}
NUMERIC_SUPPORT_SOURCE = 'rust/linkedspec-core/src/lib.rs'
NUMERIC_SUPPORT_PRIOR = 'b370de8d31e3f38da6abf8ed4702a523aa3d6d97'
NUMERIC_SUPPORT_CURRENT = '5f7e7a7b46f39df0fc5e2089b90bac33cc8628f0a80d3685ff17bedc285f8304'
CURRENT_IMAGE_OWNER = 'TYPE-REFERENCE-BOOK.1.2.20.1.11'
CURRENT_IMAGE_TABLE = 'tests/language-readiness/current-source-images.json.gz'
CURRENT_IMAGE_TABLE_SHA256 = '1b36eab6308b311933775c31da8bcb522f6dd18acb2be0a467790f3112a3f310'
CURRENT_IMAGE_HELPER = 'tools/historical_objective_images.py'
CURRENT_SUCCESSOR_OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.18.1'
CURRENT_SUCCESSOR_TABLE = 'tests/language-readiness/current-source-successors.json.gz'
CURRENT_SUCCESSOR_SHA256 = 'f9ebc109d910119055847c19dc42e4efa1e6b83b0bf4195132b530f7ea6915af'
ADDITIONAL_IMAGE_TABLE = 'tests/language-readiness/additional-source-images.json.gz'
ADDITIONAL_IMAGE_SHA256 = '33e71bf5506e09a50940f2a196ad0388f552448e77f3ed5156f37c816340c18e'
LATER_IMAGE_OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.14'
LATER_IMAGE_TABLE = 'tests/language-readiness/current-source-successors-2026-11-12.json.gz'
LATER_IMAGE_SHA256 = '5e7435081d4653fa564464c03de2bce7c6f8c645fb1cc0514b507cb949d76899'
RAM_CI_OWNER = LATER_IMAGE_OWNER
RAM_CI_ACTIVATION = 'b370de8d31e3f38da6abf8ed4702a523aa3d6d97'
RAM_CI_TABLE = 'tests/language-readiness/ram-preflight-ci-evolution.json.gz'
RAM_CI_TABLE_SHA256 = 'a3ecce2d9a1157cbd86fffa065b07997008b83f9f3d15a40e917c74ca96ea2a7'
RAM_CI_SUPPORT = (
    'doctrine/project_data_storage/python_entrypoints.json',
    'doctrine/project_data_storage/python_temporary_owners.json',
    'tools/host_ram_usage.sh', 'tools/ram_guard.sh', 'tools/test_ram_guard.py',
)
ARTIFACT_CI_OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.45.1.1.1.0'
ARTIFACT_CI_ACTIVATION = '809ce9e4b9131534879b4113cc0939ad8eeb6145'
ARTIFACT_CI_TABLE = 'doctrine/generated_artifact_ci.json'
ARTIFACT_CI_TABLE_SHA256 = 'ee7d891fbf857f5794854302f83f478fae7ebe615547036706d7d7096661f338'
MONITOR_CI_OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.45.2.2'
MONITOR_CI_ACTIVATION = '1c8a64295f27dd8a04abb434159bb40c2b0afe41'
MONITOR_CI_TABLE = 'doctrine/monitor_retention_ci.json'
MONITOR_CI_TABLE_SHA256 = '50de354eb243017383ad76f8b9011298b7913cf2e16707d150df6d7cdfd2e725'
DECLARATION_CI_OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.45.3.0'
DECLARATION_CI_ACTIVATION = '457a1a6fa09461fc7c472b91c47710d47e8e2fad'
DECLARATION_CI_TABLE = 'doctrine/generated_artifact_declaration_ci.json'
DECLARATION_CI_TABLE_SHA256 = '7adb5612c980f8446c3a2c2fcd5b47a73ace3ad01f7aef43c653622536634495'
DECLARATION_CI_SOURCES = (
    'tools/check_generated_artifacts.py', 'tools/run_ci_local.sh',
    'tools/test_generated_artifacts.py',
)
ARTIFACT_CI_SUPPORT = (
    '.githooks/pre-commit', 'doctrine/generated_artifacts.json',
    'scripts/check_doctrines.sh', 'scripts/check_generated_artifacts.sh',
    'tools/check_generated_artifacts.py', 'tools/historical_objective_images.py',
    'tools/test_generated_artifacts.py',
)
DECLARATION_CI_SUPPORT = tuple(path for path in ARTIFACT_CI_SUPPORT
                               if path not in DECLARATION_CI_SOURCES)
TASK_INDEX_CI_OWNER = 'GENERATED-TASK-INDEX.1.1'
TASK_INDEX_CI_ACTIVATION = 'fa808b5042afabca693f710f5feee1e66ad22c8b'
TASK_INDEX_CI_TABLE = 'doctrine/task_index_ci.json'
TASK_INDEX_CI_TABLE_SHA256 = '296c9885ed90532399496412b134616b9516db37465f0c0ae7e666f470aef5f5'
TASK_INDEX_CI_SOURCES = (
    'doctrine/project_data_storage/python_entrypoints.json',
    'doctrine/project_data_storage/python_temporary_owners.json',
    'tools/run_ci_local.sh',
)
TASK_INDEX_CI_SUPPORT = (
    'doctrine/generated_artifacts/task-indexes.json',
    'doctrine/task_partitions/FUTURE-PARITY-BACKLOG.json',
    'doctrine/task_partitions/SESSION-STARTUP-READING.json',
    'doctrine/task_partitions/TYPE-REFERENCE-BOOK.json',
    'doctrine/readme_stability/routes.jsonl',
    'scripts/check_task_tree_partitions.pl',
    'scripts/check_startup_task_partitions.pl',
    'scripts/check_task_tree_current_ids.pl',
    'scripts/check_task_tree_metadata.sh',
    'tools/task_tree_index.py',
    'tools/TaskTreeInputs.pm',
    'tools/read_task_tree.pl',
    'tools/update_task_tree_index.pl',
    'tools/test_task_tree_index.py',
    'tools/task_narrative.py',
    'tools/check_task_narrative.py',
    'tools/read_task_narrative.py',
    'tools/migrate_task_narrative.py',
    'tools/check_claim_verification.py',
    'tools/reference_scope.py',
    'tools/test_claim_verification_cache.py',
    'tools/test_task_narrative.py',
    'tools/check_task_tree_closed_capability_markers.py',
    'tools/historical_objective_images.py',
)
DART_CI_SOURCES = (
    'doctrine/project_data_storage/python_temporary_owners.json', 'tools/run_ci_local.sh',
)
DART_CI_SUPPORT = ('tools/run_dart_local.sh', 'tools/test_dart_format_verification.py')
DART_CI_ADMISSION = dict(version=1, owner='DART-STARTUP-READING.2.24.2',
    activation_commit='e00770976328a86ec59590bdacd3c1a7aae80c5f',
    sources=[
        dict(path=DART_CI_SOURCES[0],
             before_sha256='6c4d077d6e0d9dc500a6ee42e431d512a3ca06252f416c0ff47dc13e23a5149d',
             current_sha256='79cfe56d61921900bdb3fd2f9b241d3aa075652a0446afcf001ac1c674e3a215'),
        dict(path=DART_CI_SOURCES[1],
             before_sha256='df4c425710586cdafaa561301adf19992f14880722b79990841f4f2598399c10',
             current_sha256='3808b22529d3179c7432add2565e7daf4231a5df48d8ef80dd1da09f6aae42f5'),
    ], support=[
        dict(path=DART_CI_SUPPORT[0], sha256='0ecc3a8db253e94d684bad50fa66654b8d73a969e81bba0dc5c37d376599b4bf'),
        dict(path=DART_CI_SUPPORT[1], sha256='13c7c7176c615312ee1f4c49566890d1d2914cc409fe75782849c2ee61de4511'),
    ])
PROGRESSIVE_SOURCE_IMAGES = (
    ('capability_conformance/progressive_span_dispatch_contract.json',
     '3bc07c7968f8667d330c2c8b2f47d1f574750ab0699106385fdf8c3a852b5913',
     '2b1f177cb1b6e57ce5972f67ef4ba476716db5665a676b6979f5a3e3357e9f44'),
    ('dart/test/progressive_span_dispatch_contract_test.dart',
     '3014fb4ae570c7393f2de6863585fb99ffeb438e165fcee8aaf1bf5a7e222b8c',
     '7aeed11eecb8567ef0833e9bb8913d9dce67087d85606cf813f15b36d8544cc2'),
    ('julia/test/progressive_span_dispatch_contract_test.jl',
     '62deb068c34a67e71ef26b693c9097a11c2b54ef844f3988c19d4f3dbe1760e1',
     '4499838dd748380dda305ea9d496681a75268da37404133de81d498fdbe6a258'),
    ('lua/test/progressive_span_dispatch_contract_test.lua',
     '10ad5e29d40a8a2d486c8842850cf1528aba9797bd4f16d3652cd5db9eef926b',
     '8d456ffcf39aa2838c865a115e6bfdb3701f92d1b469e9fa583a973709bf28dd'),
    ('rust/linkedspec-runtime/tests/progressive_span_dispatch_contract.rs',
     'd42ccfbe4c8a6307b568db3637cea1cc83868aeac8b6ec17b5ee06958db6e9b9',
     '089e7813cfa40a3358c09d04bd21dd621e169caebc7edc509792f3dd75ec5693'),
    ('t/progressive_span_dispatch_perl_contract.t',
     '9180f6ac7b5e64d2adc8db8dac11637f8054e0c02eb9cd3e05cfcb5e8ccd3ded',
     'c404ebf3031e3ebc6c98a482d5b0902e51762779dcbc50e065e1ecf4ca71d372'),
    ('tools/check_progressive_span_dispatch_contract.py',
     '329d04e3f153f54d78180ce9b8256135f95bb06dee2c742880958af26b019990',
     '5e6bb427f1bffe8a870123999d80b29d0f4583160030f2b0f7a2ecfda01c6d49'),
)
PROGRESSIVE_SOURCE_SUPPORT = ('tools/test_dart_progressive_carrier_owners.py',)
PROGRESSIVE_SUPPORT_SHA256 = '32e20de1c3d75b2c726f796eafa51a31380086b7651a1ba0a337b2fce2999242'
IMAGE_EVOLUTION_INPUTS = (CURRENT_IMAGE_TABLE, CURRENT_IMAGE_HELPER, CURRENT_SUCCESSOR_TABLE,
                          ADDITIONAL_IMAGE_TABLE, LATER_IMAGE_TABLE, RAM_CI_TABLE,
                          ARTIFACT_CI_TABLE, MONITOR_CI_TABLE,
                          DECLARATION_CI_TABLE, TASK_INDEX_CI_TABLE) + RAM_CI_SUPPORT + ARTIFACT_CI_SUPPORT + TASK_INDEX_CI_SUPPORT + DART_CI_SUPPORT + PROGRESSIVE_SOURCE_SUPPORT + (
    'dart/test/hash_constructor_splice_test.dart',
    'dart/test/fixtures/hash_constructor_splice_contract.json',
    'tools/probe_dart_hash_splice.dart',
)
STORAGE_INVENTORY_OWNER = 'TYPE-REFERENCE-BOOK.1.2.20.1.19'
STORAGE_INVENTORY_TABLE = 'tests/language-readiness/perl-storage-inventory-evolution.json.gz'
STORAGE_INVENTORY_TABLE_SHA256 = '99e0726f0a51a06d4e2d86e030ee9385ba83bac85f03c0656396f266f4dbe164'
PERL_STORAGE_MANIFEST = 'doctrine/project_data_storage/perl_temporary_owners.json'
PERL_STORAGE_MANIFEST_BEFORE = 'bbe2494492873f88b8542b0c965aee5fae1f781dc1151c90b8bcc181fb97d7e7'
PERL_STORAGE_MANIFEST_AFTER = '9cc740193fc24cb63f67c1e0661a67c5d349ed958a0f30cd5c5d3f9c264d4e9e'
PERL_STORAGE_ADDITIONS = (
    't/and_per_regex_lifecycle.t', 't/attached_switch_validation.t',
    't/conditional_recognition_attempt.t', 't/literal_predicate_admission.t',
    't/recognition_effect_carriers.t',
)
PHASE0_FIXTURE_OWNER = 'TYPE-REFERENCE-BOOK.1.2.20.1.21'
PHASE0_FIXTURE = 't/phase0_regression.t'
PHASE0_HOST_PREDICATE_BASE = 'a01638d1198c50f586edf4bd8158d9a3468fbd6a'
PHASE0_HOST_PREDICATE_BEFORE = '21c4ce4593e9a87381f18576091e210ae221782aac4c2991d87738b4cd5a912e'
PHASE0_HOST_PREDICATE_AFTER = 'd5cd7d90b97e61616052e245e8909ebbb1da4bcbb07d6037d9475370c76e1af0'
PHASE0_FIXTURE_TABLE = 'tests/language-readiness/phase0-fixture-calibration.json.gz'
PHASE0_FIXTURE_SHA256 = '4d16bd8b938d30f5f5fa7885931242ea195ed8316be60e36d54d282b452ef45e'
PHASE0_VALUE_OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.18.1'
PHASE0_VALUE_TABLE = 'tests/language-readiness/phase0-value-calibration.json.gz'
PHASE0_VALUE_SHA256 = '83a26ab17b802e800a44650b59e07d794a804bdf3d752936870c15f8e00b199c'
PHASE0_VALUE_ACTIVATION = '7289836f28e4873463ad1c50d354d8e66c77af8d'
PHASE0_VALUE_BEFORE = 'c2d8dca7786c285e99b81802755aeb9d4563b0e62a55e0801e203d1e637d1d80'
PHASE0_HANDLER_OWNER = 'DART-STARTUP-READING.2.4.4.4'
PHASE0_HANDLER_COMMIT = '49ae6e904610d763b595af4b5f59b92813a10c6d'
PHASE0_HANDLER_PARENT = '21fde423240e12d1bae1abdea7eb1dbf45c8cb0f'
PHASE0_HANDLER_BEFORE = '4e08e2902f0f1be108b2a120fb04b44247733e7261593a6e4d46838f46f56a2d'
PHASE0_HANDLER_AFTER = '057c73826e000e5cef7dd78fd716c195b6251c6444e1242b14851641adec9ef8'
PHASE0_HANDLER_SUBTESTS = (
    'spec_entry_runtime_handler_records_compile_failure_context',
    'compiler_pipeline_records_structured_runtime_parser_failure_for_outer_die',
)
PHASE0_RUNTIME_AFTER = 'd387b3bb677bacfd36115ec59712653475860ec0c0ab830c67148b1aa7fb0c2e'
PHASE0_RUNTIME_SUBTESTS = (
    'get_parser_malformed_handler_runtime_error',
    'get_parser_runtime_ctx_ref_records_runtime_parser_failure_with_spec_identity',
    'get_parser_runtime_ctx_ref_records_invalid_input_ref_with_spec_identity',
    'compiler_pipeline_records_structured_runtime_parser_failure_for_invalid_input_ref',
    'compiler_pipeline_clears_stale_runtime_handler_error_after_successful_parse',
    'compiler_pipeline_records_structured_runtime_parser_failure_for_missing_top_rule_label',
    'compiler_pipeline_records_structured_runtime_parser_failure_for_missing_top_rule_handler',
    'compiler_pipeline_records_structured_runtime_parser_failure_for_missing_top_rule_descriptor_entry',
    'emit_context_canonical_action_ir_ignores_line_comment_semicolon_fragmentation',
)
PHASE0_ASSERTION_OWNER = 'SUPPORTING-SOURCE-READING.2.3.5'
PHASE0_ASSERTION_ACTIVATION = 'a81be13032715fb67530939940058426e89982f5'
PHASE0_ASSERTION_AFTER = 'fe4d839ff69bb8dda5cdc2e2f7523f7f78ead25f5300dc06afa8975a7210cf92'
PHASE0_ASSERTION_SUBTESTS = (
    'emit_context_lowers_method_contracts_for_capture_and_structured_return_values',
    'emit_context_lowers_contains_value_helpers',
    'spec_format_terse_2_3_5_1_array_receiver_value_chains',
    'spec_format_terse_2_3_5_3_string_receiver_value_chains',
    'multiline regex helper validation',
)
# Authored source-identity declarations for already committed product work.
# These do not replace any historical execution or claim current runtime parity.
PRODUCT_IMAGE_COMMIT = 'e00770976328a86ec59590bdacd3c1a7aae80c5f'
DIGIT_LABEL_CALL_PARENT = '767fa2c6404d53f865a34e628347eb987666a5ff'
DIGIT_LABEL_CALL_COMMIT = '64eeb7da0456367d8dda13e8b6625ac92ef264e0'
PRODUCT_IMAGE_TRANSITIONS = (
    ('dart/lib/src/action/action_parser.dart', '0db5e9e87b7c1cfaf09936b9629974787038f5e3',
     '86df15f3408ef87c0a41924274ec1b7ba9aac1a585185eca9aab047f37c37b5c',
     '3814b6e2e50ab4ee9bd05f7c090417bc3c8cab18a908eae4e47beb9ffb8aa287'),
    ('dart/lib/src/compiler/compiled_spec.dart', '0db5e9e87b7c1cfaf09936b9629974787038f5e3',
     '03a3f07cd7738db70de9f4cb660d33f5b9f04bdcb924f5860b90ce01718cb914',
     'e6167039a737f8fbb1b7c5cd7b5815f293247338d6888c9cc96011f46041a5bb'),
    ('dart/lib/src/runtime/interpreter.dart', 'b370de8d31e3f38da6abf8ed4702a523aa3d6d97',
     'e24574b96cb7d9c823ffa1951a5cd7db8e326ebcdeb610638a686de0e5881e4f',
     '0d06125ec496aede358d23806ac32c0598bb2c00a86ac7386b0bee73d64d1f0b'),
    ('dart/test/source_emitter_test.dart', '7289836f28e4873463ad1c50d354d8e66c77af8d',
     '719e73c20242486c0b5b949d2fc702b5596bcd80d4f6c868b39318ff346f60bb',
     'c09a020b9e86ebd2cdac116d32504d41143d7aa0bbb8bc48619db883bb5b1aeb'),
    ('perl/LinkedSpec/ActionIR/Contracts.pm', '0db5e9e87b7c1cfaf09936b9629974787038f5e3',
     '1cf6d6f5606a1199234f9587650763a60088e25d1bd35cc0c2046e295b801f96',
     '1693fb15c71af21bf6e0d9f31ab1e9f054adb66375d5bc925b6c65dc2aa1e4c6'),
    ('perl/LinkedSpec/Compiler.pm', '0db5e9e87b7c1cfaf09936b9629974787038f5e3',
     '6dfcf226b62c1707e7a1aa4248db7b43328125ccaa56f67ad9ec1051657c2732',
     '465711aa108aba5be83f5d83571e5d5ed7c1d7ce5186a769865a45b18f6715b3'),
    ('rust/linkedspec-core/src/expr.rs', '0db5e9e87b7c1cfaf09936b9629974787038f5e3',
     '81e72383a971ce6c8c306a8d6a7550ac1304b7cd5be31781daa72506ce8127bf',
     'b759ce79cf00ece49e244dd3d04b62d9bc341f62f901b9e06e5e0c1c6c076a2e'),
    ('rust/linkedspec-runtime/src/engine.rs', 'b370de8d31e3f38da6abf8ed4702a523aa3d6d97',
     '7b4a57ff08dc97b80975d6e26c838d8c70766d54f3bd0d25d672fe11d008ebbb',
     '0fcb7f50cb5a3b97264a311f4ce37953e6ffc20f6d8127bf9a828c359f1d36e5'),
)
# First admissions use each original milestone's exact committed source image.
PRODUCT_FIRST_IMAGES = (
    ('dart/lib/linkedspec_dart.dart', '2aeed31ff571025cff1040593015683400caa7c0',
     'ed9cb30217d06fab11232ae0f47a208fd29266b2f273adf3e5a7f9f82f61a07c',
     '978a2329360cad42295ceb7788c2f40ce48a45745e46d4ec330153157bb6edb6'),
    ('dart/lib/src/action/action_contracts.dart', '2aeed31ff571025cff1040593015683400caa7c0',
     '2dca43dae8e53cdfe6d5253e134e8fe05e8119decfa0a0496faaef45d231cc6f',
     '9815319430039086134128ff3f2c7ef3918a9b5356002850f02629b81502d4b3'),
    ('dart/lib/src/runtime/matching.dart', '8ea0c1107889b02e68eeb874970ecdbb4bb41ab2',
     '4a8ae6e9367ab29817e18feb9df25e92a15171fa2456d4a7e18bacd455d12c57',
     '9bb2dd6d9bb785b9a8a2b21dbe6473cfd222d4941f258be46104f430a071ed8d'),
    ('dart/test/inter_match_gap_capture_contract_test.dart', '2aeed31ff571025cff1040593015683400caa7c0',
     'b2b49d1abad130045ec8449bc8cd1c2a8d6012fddc1b7d45c4f29d7757636a94',
     '6b0254543ed7dbae6583ec961d5cdaee24b2036c9664fa198035f01d50f42d73'),
    ('dart/test/recursive_observation_contract_test.dart', '2aeed31ff571025cff1040593015683400caa7c0',
     'cc4cac71e3924e77afd5f4c538a3efefc0323089aad13816dd762e87dca26249',
     '1248159031e099a742918cb06cff73f7f910195d44488fc8fc814c475824da06'),
    ('t/generated_source_contract.t', '2aeed31ff571025cff1040593015683400caa7c0',
     '4f4620c2d605d62ff3f6afd65930452a0e6fb74dc5f7e634d2aaa6da2ef6168a',
     '9c16c786c37ea96cb74f82c6e6b95d05fb083f04990c1139732f9082866c545e'),
    ('t/recursive_observation_perl_contract.t', '2aeed31ff571025cff1040593015683400caa7c0',
     'e2a343f059c2837dba157605e2e74d6b2c2ae2fb91aeb8bc27814ea704a7589b',
     'cbc7cf2aeed28ddcdfd62636a9814ae3c31e1b7c8e3c9b5181a2f2cffb3d1cf0'),
)
SEXPR_STRING_REPAIR = 'a8af71b9cfdc5685a51d1b0b160c8843a460d7a7'
SEXPR_STRING_PREDECESSOR = 'cbacbe88f4cc3ff22dda0c325e3dad1a2e7a2831'
SEXPR_STRING_FIRST_IMAGES = (
    ('dart/test/sexpr_document_v1_test.dart', SEXPR_STRING_PREDECESSOR,
     'd9f894bb807afbe04d22bd5bdcfe6e8c7e240cda6d03bb865b6e87ae1ee74fed',
     '59ccf749820e250170aec348365b51a69228332f7f9a920a9dca573c16bebfff'),
    ('julia/test/sexpr_document_v1_test.jl', SEXPR_STRING_PREDECESSOR,
     '5cc6236377eaea944d5e5466c80e651c917a5272754d770400fd26ed766eec32',
     '3f388d1c290addad66e85ab0d098f589264a751242526fe1d70cfc65f0862493'),
    ('lua/test/sexpr_document_v1_test.lua', SEXPR_STRING_PREDECESSOR,
     '2ebd290a9ddb7f10c1ead3177f7b6eecc3e259e903ddd9ff9b3d84df7ffb79ab',
     'd0a380be5c1a30d5248782d9c087755beb61e4c6670e36e22b052909205e52dd'),
)
RECEIVER_CLOSEOUT_IMAGE = '59dac4693236004a28b8488cae0906105fa20c22'
RECEIVER_CLOSEOUT_HISTORICAL = '2aeed31ff571025cff1040593015683400caa7c0'
RECEIVER_CLOSEOUT_FIRST_IMAGES = (
    ('dart/lib/src/source_emitter.dart', RECEIVER_CLOSEOUT_HISTORICAL,
     '62021b13b820cac79d2765a87a46254045ea1b253c84555d43fd7f8b74c81ecc',
     '5a7ecb29307e6a552182114c412e242f6dacec18e4264eef8bc6ce84bacb69dd'),
    ('julia/src/action/ActionAst.jl', RECEIVER_CLOSEOUT_HISTORICAL,
     '1aba267c5a5b1357392ceb0831945ff150f7fd311a847e3329360df5eeae797f',
     'a52abd91911f087ec9b0c4ccf77d6a4ca2e21fd971760d994a67120704178c13'),
    ('julia/src/action/ActionContracts.jl', RECEIVER_CLOSEOUT_HISTORICAL,
     '231d2d83bc271adc6a29139d92775241caf87a83aa5cd5ccb20c2f90f60afb84',
     '739686b345cfa99e48832c8992775fc3dc356bdf57528ea66166af86682e1ef9'),
    ('julia/src/runtime/BoundedChildParseAuthority.jl', RECEIVER_CLOSEOUT_HISTORICAL,
     'd926a419d9aee216974b13ddeb9247cf3e44188aa92cbddce13f1eb78daa7359',
     '53cdf4419a06db88cc92113af97708c91492d85f41db2a1dd6a633ba249b137d'),
    ('julia/src/source/SourceEmitter.jl', RECEIVER_CLOSEOUT_HISTORICAL,
     '76828ce9b6ecfa995aace3e2e87620789d183bd0a24a005c97a505f22ad39567',
     '3a6f9e7075761dafd4d29a0b1ad9661b2bbe4943dd0a13e9d1675b0fcdee6760'),
    ('julia/test/inter_match_gap_capture_contract_test.jl', RECEIVER_CLOSEOUT_HISTORICAL,
     '79426ada8ed54a82f431a1b45c2a32ca5cf547ce6c2da5a9ad37154755cbbf0e',
     '545698595037906cc47c401d87ec923ac05f2140971a0bbd4ed0d44f1463922c'),
    ('lua/src/linkedspec/action_ast.lua', RECEIVER_CLOSEOUT_HISTORICAL,
     '5900fa7f3bb883a7bb3d5c987e840945edea97155e257257e8103f3a832668d5',
     'e7381b83ac713e1311f18635c9cfdaa35fe2f13af2bdc4695df9387ca2272f2a'),
    ('perl/LinkedSpec/Runtime.pm', '8ea0c1107889b02e68eeb874970ecdbb4bb41ab2',
     'd6f430b97936639be7c00711af796c493b95c65e6b9c168c965942dd8bab4b26',
     '3fcfeb30871322859a53fc90acca5dd6ac37e0a09ed4704ea0568e1e8ec30496'),
    ('rust/linkedspec-core/src/callable_contract.rs', RECEIVER_CLOSEOUT_HISTORICAL,
     '2b24993078757eb4005d71a22fa2e1d1e7266ab34eb80f8275b4b37bfb247605',
     'e4a09eee9ce5b0727cdcb776aea32840a0bc486b0200c32e988be465d7c80caf'),
    ('rust/linkedspec-core/src/compiler.rs', RECEIVER_CLOSEOUT_HISTORICAL,
     '7a1a92eaf5ed7bc93392bc5666ac5cb061c573ac04fde3499139d2fc055dccda',
     'a5b382016e0ca0c548c584d41fe6ae96fbacb21e809eb9e57495dc891e816386'),
    ('rust/linkedspec-runtime/src/source_emitter.rs', RECEIVER_CLOSEOUT_HISTORICAL,
     '4cf298eadd4603690d57794d76f8397e5bf026a70ac617377360650e4880b64b',
     '8e642debad07854c5c6900b22a94a2f335a1f7f5f4376d3f7060ff273af14e5b'),
    ('rust/linkedspec-runtime/tests/inter_match_gap_capture_contract.rs', RECEIVER_CLOSEOUT_HISTORICAL,
     '88464bdfd412b91f4e9cebd2424ee78581f17132498e4113e9e5e008ce43a84d',
     '18bf7233774a7e3e832e3d6fd168e52808b940b27e67354bddb867d4c8a6b7dd'),
)
_IMAGE_MODULE = None


def product_first_image_admissions(records=PRODUCT_FIRST_IMAGES, *,
                                   owner='DART-STARTUP-READING.2.24.2',
                                   revision=PRODUCT_IMAGE_COMMIT):
    # Feed authored declarations to the existing validated data interface.
    # Serialization stays in memory; no generated table or snapshot is retained.
    protected = set(RUST_NUMERIC_IMAGES) | {
        DART_SIGNED_SOURCE, PHASE0_FIXTURE, 'tools/run_ci_local.sh',
        'tools/test_perl_project_data_storage.sh', 'tools/check_public_aggregate_selector_surface.py',
    }
    require(not {row[0] for row in records} & protected,
            'product first image crosses existing evolution')
    data = dict(schema_version=1, owner=owner, activation_commit=revision,
        images=[dict(path=name, historical_sha256=before, prior_revision=prior,
                     prior_sha256=before, current_sha256=after)
                for name, prior, before, after in records])
    raw = gzip.compress(json.dumps(data, sort_keys=True).encode(), mtime=0)
    return _IMAGE_MODULE.ImageAdmissions(raw, digest(raw), git)


class CurrentProductImageAdmissions:
    """Validate current committed bytes before the unchanged historical views."""

    def __init__(self, baseline, transitions=PRODUCT_IMAGE_TRANSITIONS,
                 revision=PRODUCT_IMAGE_COMMIT):
        self.baseline = baseline
        self.data, self.rows = baseline.data, baseline.rows
        previous = {row['path']: row for row in baseline.report()}
        require(bool(transitions) and all(len(row) == 4 for row in transitions),
                'product image declarations')
        names = [row[0] for row in transitions]
        require(set(names) <= set(previous) and PHASE0_FIXTURE not in names,
                'product image scope')
        require(names == sorted(set(names)), 'product image declarations order')
        self.declarations = tuple(tuple(row) for row in transitions)
        self.revision = revision
        self.before, self.current, self.after_hashes = {}, {}, {}
        for name, prior, before_hash, after_hash in self.declarations:
            row = previous[name]
            require(row['activation_commit'] == prior and row['current_sha256'] == before_hash
                    and before_hash != after_hash, 'product image predecessor mismatch: ' + name)
            self.before[name] = baseline.image(prior, name, before_hash)
            self.current[name] = baseline.image(revision, name, after_hash)
            self.after_hashes[name] = after_hash
        for prior in {row[1] for row in self.declarations}:
            require(git('merge-base', prior, revision).strip() == prior.encode(),
                    'product image ancestry mismatch')

    def image(self, *args):
        return self.baseline.image(*args)

    def predecessor(self, name, current):
        return self.baseline.predecessor(name, current)

    def read_predecessor(self, name, read):
        return self.baseline.read_predecessor(name, read)

    def verify(self, sources, read):
        for name, expected in self.current.items():
            require(read(name) == expected, 'unreviewed current source image: ' + name)
        def preceding(name):
            return self.before[name] if name in self.before else read(name)
        self.baseline.verify(sources, preceding)
        return self.report()

    def report(self):
        rows = []
        for old in self.baseline.report():
            name = old['path']
            if name in self.current:
                rows.append(dict(old, owner='DART-STARTUP-READING.2.24.2',
                    activation_commit=self.revision, current_sha256=self.after_hashes[name],
                    previous_current_admission=old,
                    source_stage='exact committed product image; every prior image admission retained',
                    scope='Source identity only; historical executions/results unchanged; current runtime admission separately required'))
            else:
                rows.append(old)
        return rows

    def falsify(self, sources, read):
        return _IMAGE_MODULE.ImageAdmissions.falsify(self, sources, read)

    def falsify_declarations(self, sources, read):
        declarations = list(self.declarations)
        first = declarations[0]
        def changed(index, value):
            row = tuple(value if i == index else item for i, item in enumerate(first))
            return [row, *declarations[1:]]
        blob = git('rev-parse', f'{self.revision}:{first[0]}').decode().strip()
        cases = (
            ('duplicate', declarations + declarations[:1], self.revision, 'product image declarations'),
            ('reordered', declarations[::-1], self.revision, 'product image declarations'),
            ('unexpected-path', changed(0, 'tools/unreviewed-source.py'), self.revision, 'product image scope'),
            ('prior-revision', changed(1, self.revision), self.revision, 'product image predecessor mismatch'),
            ('prior-hash', changed(2, '0' * 64), self.revision, 'product image predecessor mismatch'),
            ('current-hash', changed(3, '0' * 64), self.revision, 'committed source image mismatch:'),
            ('omitted', declarations[1:], self.revision, 'unreviewed current source image:'),
            ('old-current-revision', declarations, first[1], 'committed source image mismatch:'),
            ('blob-revision', declarations, blob, 'image revision is not a commit'),
        )
        rejected = []
        for label, candidate, revision, expected in cases:
            try:
                CurrentProductImageAdmissions(self.baseline, candidate, revision).verify(sources, read)
            except ValueError as error:
                require(str(error).startswith(expected), 'unrelated product image rejection: ' + label)
                rejected.append(label)
            else:
                raise ValueError('product image declaration admitted: ' + label)
        return rejected


def current_image_admissions(read):
    global _IMAGE_MODULE
    if _IMAGE_MODULE is None:
        spec = importlib.util.spec_from_file_location('historical_objective_images', ROOT / CURRENT_IMAGE_HELPER)
        _IMAGE_MODULE = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(_IMAGE_MODULE)
    images = _IMAGE_MODULE.ImageAdmissions(read(CURRENT_IMAGE_TABLE), CURRENT_IMAGE_TABLE_SHA256, git)
    require(images.data['owner'] == CURRENT_IMAGE_OWNER, 'current image admission owner mismatch')
    successors = _IMAGE_MODULE.ImageAdmissions(read(CURRENT_SUCCESSOR_TABLE), CURRENT_SUCCESSOR_SHA256, git)
    require(successors.data['owner'] == CURRENT_SUCCESSOR_OWNER, 'successor image admission owner mismatch')
    later = _IMAGE_MODULE.ImageAdmissions(read(LATER_IMAGE_TABLE), LATER_IMAGE_SHA256, git)
    require(later.data['owner'] == LATER_IMAGE_OWNER, 'later image admission owner mismatch')
    successors = _IMAGE_MODULE.SuccessorImageAdmissions(successors, later, protected=(PHASE0_FIXTURE,))
    layered = _IMAGE_MODULE.SuccessorImageAdmissions(images, successors, protected=(PHASE0_FIXTURE,))
    additional = _IMAGE_MODULE.ImageAdmissions(read(ADDITIONAL_IMAGE_TABLE), ADDITIONAL_IMAGE_SHA256, git)
    require(additional.data['owner'] == CURRENT_SUCCESSOR_OWNER, 'additional image admission owner mismatch')
    baseline = _IMAGE_MODULE.AdditionalImageAdmissions(layered, additional)
    baseline = _IMAGE_MODULE.AdditionalImageAdmissions(baseline, product_first_image_admissions())
    sexpr_strings = product_first_image_admissions(
        SEXPR_STRING_FIRST_IMAGES, owner='SEXPR-DOCUMENT-INTEGRATION.3',
        revision=SEXPR_STRING_REPAIR)
    baseline = _IMAGE_MODULE.AdditionalImageAdmissions(baseline, sexpr_strings)
    receiver_closeout = product_first_image_admissions(
        RECEIVER_CLOSEOUT_FIRST_IMAGES, owner='SESSION-STARTUP-READING.58.3',
        revision=RECEIVER_CLOSEOUT_IMAGE)
    baseline = _IMAGE_MODULE.AdditionalImageAdmissions(baseline, receiver_closeout)
    return CurrentProductImageAdmissions(baseline)


COMPILER_SCAN_BEFORE = b"    local *LinkedSpec::ActionIR::Scanner::scan_contract_ir_events = sub {\n"
COMPILER_SCAN_AFTER = b"    local *LinkedSpec::ActionIR::Scanner::_scan_executable_contract_ir_events = sub {\n"
BOUNDARY_IMPORT = b"use LinkedSpec::ActionIR::BoundaryLabels ();\n"
BOUNDARY_LOOP_BEFORE = br'''     for my $boundary (split(/\s*,\s*/, $+{boundaries})) {
      if ($boundary =~ /\A(["'])(.*)\1\z/s) {
       $boundary = $2;
       $boundary =~ s/\\(["'\\])/$1/g;
      }
'''
BOUNDARY_LOOP_AFTER = b"     for my $boundary (@{LinkedSpec::ActionIR::BoundaryLabels::_decode_recognized_labels($+{boundaries})}) {\n"
OCCURRENCE_ANCHOR = b"subtest 'actionir_canonical_events_require_avoids_core_load_until_build' => sub {\n"
OCCURRENCE_INSERTION = (
    b"subtest 'actionir_residual_occurrence_order_regression' => sub {\n"
    b"    plan tests => 2;\n"
    b"    my ($exit_code, $out, $err) = run_perl_snippet_in_subprocess(<<'PERL');\n"
    b"my $result = do './t/canonical_event_occurrence_order.t';\n"
    b"die $@ if $@;\n"
    b'die "queue regression did not load: $!" unless defined $result;\n'
    b"PERL\n"
    b"    is($exit_code, 0, 'permanent queue occurrence/ownership regression passes') or diag($err || $out);\n"
    b"    like($out, qr/^1\\.\\.[1-9][0-9]*$/m, 'the complete standalone assertion plan actually ran');\n"
    b"};\n"
)
# Only these reviewed CI insertions and Perl inventory replacements may evolve
# historical executable inputs. Normalization must recover every original byte.
TASK_EVIDENCE_CI_OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.3'
TASK_EVIDENCE_CI_PATHS = (
    'tools/test_diagnosis_evidence.py',
    'docs/checkpoints/task-acceptance-backend-scope/test_restoration_boundary.py',
    'docs/checkpoints/task-acceptance-backend-scope/test_publish.py',
)
TASK_EVIDENCE_CI_INSERTIONS = (
    (b'bash "$REPO_ROOT/scripts/check_doctrines.sh"\n\n',
     b'log "checking task-evidence path coverage through isolated indexes"\n'
     b'require_tracked_file tools/test_diagnosis_evidence.py\n'
     b'bash "$REPO_ROOT/tools/run_python_project_data.sh" tools/test_diagnosis_evidence.py\n'
     b'require_tracked_file docs/checkpoints/task-acceptance-backend-scope/test_restoration_boundary.py\n'
     b'bash "$REPO_ROOT/tools/run_python_project_data.sh" docs/checkpoints/task-acceptance-backend-scope/test_restoration_boundary.py\n'
     b'require_tracked_file docs/checkpoints/task-acceptance-backend-scope/test_publish.py\n'
     b'bash "$REPO_ROOT/tools/run_python_project_data.sh" docs/checkpoints/task-acceptance-backend-scope/test_publish.py\n\n'),
)
RESTORATION_CI_INSERTIONS = (
    (b'require_command julia\n\n',
     b'if [[ "$(uname -s)" == Darwin ]]; then\n'
     b' log "checking macOS sandbox initialization required by process locality"\n'
     b" /usr/bin/sandbox-exec -p '(version 1) (allow default)' /usr/bin/true ||\n"
     b'  fail "macOS sandbox initialization denied; rerun this complete staged candidate in approved host execution (docs/knowledge/project-data-process-locality-proof.md)"\n'
     b'fi\n\n'),
    (b'bash "$REPO_ROOT/scripts/check_doctrines.sh"\n\n',
     b'log "checking bounded NUL-delimited path transport in the path/storage doctrines"\n'
     b'require_tracked_file tools/test_doctrine_path_streaming.py\n'
     b'bash "$REPO_ROOT/tools/run_python_project_data.sh" tools/test_doctrine_path_streaming.py\n'
     b'\n'
    ),
    (b'PERL5LIB= prove t/knowledge_map_header_lists.t\n',
     b'\n'
     b'log "checking atomic Knowledge Map publication and failure preservation"\n'
     b'require_tracked_file tools/test_knowledge_map_atomic_output.py\n'
     b'bash "$REPO_ROOT/tools/run_python_project_data.sh" tools/test_knowledge_map_atomic_output.py\n'
     b'\n'
     b'log "checking compact Knowledge metadata, immutable claim reuse and maintained scope controls"\n'
     b'for fixture in tools/test_knowledge_map_projection.py tools/test_claim_verification_cache.py tools/test_reference_scope.py tools/test_task_narrative.py tools/test_historical_objective_images.py \\\n'
     b'    docs/checkpoints/document-pressure-restoration/review.py \\\n'
     b'    docs/checkpoints/document-pressure-restoration/book_review.py; do\n'
     b'  require_tracked_file "$fixture"\n'
     b'  bash "$REPO_ROOT/tools/run_python_project_data.sh" "$fixture"\n'
     b'done\n'
     b'require_tracked_file tools/historical_objective_images.py\n'
     b'require_tracked_file tests/language-readiness/current-source-images.json.gz\n'
     b'log "checking paged exact document-history catalogs"\n'
     b'require_tracked_file t/document_history_catalog.t\n'
     b'PERL5LIB= prove t/document_history_catalog.t\n'
    ),
)

CI_INSERTIONS = (
    (b"require_tracked_file tools/check_typed_source_location_contract.py\n",
     b"require_tracked_file tools/check_language_closure_contract.py\n"
     b"require_tracked_file capability_conformance/language_closure_contract.json\n"),
    (b"perl tools/check_capability_conformance.pl\n\n",
     b'log "checking language closure operation/scope/reference structure"\n'
     b"bash tools/run_python_project_data.sh tools/check_language_closure_contract.py\n\n"),
)
COMPOSED_CI_INSERTIONS = (
    (b"require_tracked_file capability_conformance/language_closure_contract.json\n",
     b"require_tracked_file tools/check_composed_objective_contract.py\n"
     b"require_tracked_file capability_conformance/composed_objective_contract.json\n"
     b"require_tracked_file tests/language-readiness/composed/diagnostic.spec\n"
     b"require_tracked_file tests/language-readiness/composed/normalization.spec\n"
     b"require_tracked_file tests/language-readiness/composed/diagnostic-invalid-arity.spec\n"),
    (b"bash tools/run_python_project_data.sh tools/check_language_closure_contract.py\n\n",
     b'log "checking neutral composed objective fixtures and independent observations"\n'
     b"bash tools/run_python_project_data.sh tools/check_composed_objective_contract.py\n\n"),
)
PUSH_CI_INSERTIONS = (
    (b"require_tracked_file t/phase0_regression.t\n",
     b"require_tracked_file t/codeblock_push_composition_perl.t\n"),
    (b"PERL5LIB= prove -Iperl t/callable_codeblock_literal_contract.t\n",
     b'\nlog "running Perl deferred push composition and caller-identity fixture"\n'
     b"PERL5LIB= prove -Iperl t/codeblock_push_composition_perl.t\n"),
)
SIGNED_ARRAY_SELECTOR_OWNER = "TYPE-REFERENCE-BOOK.1.2.17.2"
SIGNED_ARRAY_SELECTOR_CI_INSERTIONS = (
    (b"require_tracked_file t/callable_codeblock_literal_contract.t\n",
     b"require_tracked_file t/signed_array_selector_perl_contract.t\n"
     b"require_tracked_file tests/numeric-codeblocks/signed-array-selectors.json\n"),
    (b"perl -c -Iperl t/callable_codeblock_literal_contract.t\n",
     b"perl -c -Iperl t/signed_array_selector_perl_contract.t\n"),
    (b"PERL5LIB= prove -Iperl t/callable_codeblock_literal_contract.t\n",
     b'\nlog "running Perl signed-array selector contract and public route fixture"\n'
     b"PERL5LIB= prove -Iperl t/signed_array_selector_perl_contract.t\n"),
)
NORMALIZATION_CI_INSERTIONS = (
    (b"require_tracked_file tests/language-readiness/composed/normalization.spec\n",
     b"require_tracked_file tests/language-readiness/composed/normalization-calls.spec\n"
     b"require_tracked_file t/composed_normalization_perl.t\n"
     b"require_tracked_file docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.1-fresh.pl\n"),
    (b"PERL5LIB= prove -Iperl t/codeblock_push_composition_perl.t\n",
     b'\nlog "running Perl call-form normalization source and native/fresh object controls"\n'
     b"PERL5LIB= prove -Iperl t/composed_normalization_perl.t\n"),
)
ARTIFACT_RECOVERY_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1"
ARTIFACT_CI_INSERTIONS = (
    (b'require_tracked_file docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.1-fresh.pl\n',
     b'require_tracked_file tests/language-readiness/recover_objective_audit_inputs.py\n'
     b'require_tracked_file tests/language-readiness/artifacts/objective-audit-inputs.zip\n'
     b'require_tracked_file tests/language-readiness/artifacts/objective-audit-inputs.json\n'
     b'require_tracked_file docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-proof.py\n'
     b'require_tracked_file docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-archive.py\n'
     b'require_tracked_file docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.0-census.py\n'
     b'require_tracked_file docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.0-verification.json\n'
     b'require_tracked_file tests/language-readiness/verify_objectives.py\n'
     b'require_tracked_file docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.1-verification.json\n'
     b'require_tracked_file docs/language-readiness/objective-reconciliation.md\n'
     b'require_tracked_file docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.1.3.1.2.3-verification.json\n'
     b'require_tracked_file docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.1.3.2.7-verification.json\n'
     b'require_tracked_file docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.1.3.3.5-verification.json\n'
    ),
    (b'bash tools/run_python_project_data.sh tools/check_composed_objective_contract.py\n\n',
     b'log "checking isolated historical artifact recovery and read-denied audit"\n'
     b'bash tools/run_python_project_data.sh docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-proof.py\n'
     b'\n'
    ),
)

RAW_READINESS_OWNER = "SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.1"
RAW_READINESS_CI_INSERTIONS = (
    (b"require_tracked_file t/phase0_regression.t\n",
     b"require_tracked_file perl/LinkedSpec/ActionIR/RawDependencies.pm\n"
     b"require_tracked_file t/actionir_raw_dependency_metadata.t\n"
     b"require_tracked_file t/actionir_raw_dependency_provenance.t\n"
     b"require_tracked_file t/actionir_nested_block_source_spans.t\n"
     b"require_tracked_file t/actionir_raw_dependency_compatibility.t\n"),
    (b"perl -c -Iperl t/actionir_ast_parser.t\n",
     b"perl -c -Iperl perl/LinkedSpec/ActionIR/RawDependencies.pm\n"
     b"perl -c -Iperl t/actionir_raw_dependency_metadata.t\n"
     b"perl -c -Iperl t/actionir_raw_dependency_provenance.t\n"
     b"perl -c -Iperl t/actionir_nested_block_source_spans.t\n"
     b"perl -c -Iperl t/actionir_raw_dependency_compatibility.t\n"),
    (b"prove -Iperl t/actionir_ast_parser.t\n",
     b'\nlog "running source-bound raw dependency readiness and provenance suites"\n'
     b"PERL5LIB= prove -Iperl t/actionir_raw_dependency_metadata.t t/actionir_raw_dependency_provenance.t t/actionir_nested_block_source_spans.t t/actionir_raw_dependency_compatibility.t\n"),
)

SCALAR_RECEIVER_COPY_OWNER = "PERL-PRIVATE-FACTORY-CAPTURE.3.1.6.0.0"
SCALAR_RECEIVER_COPY_CI_INSERTIONS = (
    (b"require_tracked_file t/uniform_binding_contract.t\n",
     b"require_tracked_file t/actionir_receiver_scalar_copy.t\n"
     b"require_tracked_file t/actionir_receiver_scalar_copy_probe.pl\n"),
    (b"perl -c -Iperl t/actionir_ast_parser.t\n",
     b"perl -c -Iperl t/actionir_receiver_scalar_copy.t\n"
     b"perl -c -Iperl t/actionir_receiver_scalar_copy_probe.pl\n"),
    (b"prove -Iperl t/actionir_ast_parser.t\n",
     b'\nlog "running scalar receiver-copy regression suite"\n'
     b"prove -Iperl t/actionir_receiver_scalar_copy.t\n"),
)

KNOWLEDGE_HEADER_GATE_OWNER = "PERL-PRIVATE-FACTORY-CAPTURE.3.2.1.11"
KNOWLEDGE_HEADER_GATE_CI_INSERTIONS = (
    (b'bash "$REPO_ROOT/scripts/check_doctrines.sh"\n\n',
     b'log "checking Knowledge header list association through the public generator/checker"\n'
     b'require_tracked_file t/knowledge_map_header_lists.t\n'
     b'PERL5LIB= prove t/knowledge_map_header_lists.t\n\n'),
)

PRIVATE_FACTORY_FIXTURE_OWNER = "PERL-PRIVATE-FACTORY-CAPTURE.7"
PRIVATE_FACTORY_FIXTURE_PATHS = (
    't/actionir_method_input_captures.t',
    't/actionir_method_argument_source_frames.t',
    't/actionir_empty_expression_spans.t',
    't/actionir_ast_input_frames.t',
    't/actionir_ast_constructions.t',
    't/actionir_ast_parser.t',
    't/actionir_source_emissions.t',
    't/canonical_event_occurrence_order.t',
    't/actionir_nested_block_source_spans.t',
    't/actionir_compiler_source_membership.t',
    't/actionir_executable_source_membership.t',
    't/trace_actionir_method_lowering.t',
    't/trace_emit_context_bridge.t',
    'docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.2.2.0.3.1.0-origin-fixture.t',
    't/actionir_event_input_grants.t',
    't/actionir_input_composition_acceptance.t',
    't/actionir_factory_capture.t',
    't/actionir_emit_context_capture.t',
    't/actionir_emit_context_capture_cold.t',
    't/actionir_contract_dependency_capture.t',
    't/actionir_contract_dependency_capture_cold.t',
    't/actionir_contract_factory_capture.t',
    't/actionir_contract_factory_capture_cold.t',
    't/actionir_method_default_capture.t',
    't/actionir_method_default_capture_cold.t',
    't/actionir_method_trim_capture.t',
    't/actionir_method_trim_capture_cold.t',
    't/actionir_method_inference_capture.t',
    't/actionir_method_inference_capture_cold.t',
    't/actionir_method_inline_capture.t',
    't/actionir_method_inline_capture_cold.t',
    't/actionir_method_block_component_capture.t',
    't/actionir_method_block_component_capture_cold.t',
    't/actionir_method_local_return_capture.t',
    't/actionir_method_local_return_capture_cold.t',
    't/actionir_method_block_value_capture.t',
    't/actionir_method_block_value_capture_cold.t',
    't/actionir_method_ast_hash_key_capture.t',
    't/actionir_method_ast_hash_key_capture_cold.t',
    't/actionir_method_ast_call_capture.t',
    't/actionir_method_ast_call_capture_cold.t',
    't/actionir_method_ast_array_end_capture.t',
    't/actionir_method_ast_array_end_capture_cold.t',
    't/uniform_binding_contract.t',
    't/actionir_method_ast_assignment_capture.t',
    't/actionir_method_ast_assignment_capture_cold.t',
    't/actionir_method_value_capture.t',
    't/actionir_method_value_capture_cold.t',
    't/actionir_method_slot_capture.t',
    't/actionir_method_slot_capture_cold.t',
    't/actionir_method_general_return_capture.t',
    't/actionir_method_general_return_capture_cold.t',
    't/actionir_method_assignment_required_capture.t',
    't/actionir_method_assignment_required_capture_cold.t',
    't/actionir_method_set_key_required_capture.t',
    't/actionir_method_set_key_required_capture_cold.t',
    't/actionir_method_push_required_capture.t',
    't/actionir_method_push_required_capture_cold.t',
    't/actionir_method_regex_undef_required_capture.t',
    't/actionir_method_regex_undef_required_capture_cold.t',
    't/actionir_receiver_scalar_copy.t',
    't/actionir_array_receiver_required_capture.t',
    't/actionir_scalar_receiver_required_capture.t',
    't/actionir_hash_receiver_required_capture.t',
    't/actionir_array_end_required_capture.t',
    't/actionir_hash_index_required_capture.t',
    't/actionir_package_flow_capture.t',
    't/actionir_dropped_trim_capture.t',
    't/actionir_small_kind_capture.t',
    't/actionir_uniform_target.t',
    't/actionir_method_kind_capture.t',
    't/actionir_source_assignment_kind_capture.t',
    't/actionir_ast_optional_capture.t',
    't/actionir_tracking_predicate_capture.t',
    't/actionir_formal_trim_capture.t',
    't/actionir_named_dispatch_capture.t',
    't/actionir_flow_required_capture.t',
    't/actionir_flow_kind_capture.t',
    't/actionir_flow_default_capture.t',
    't/actionir_control_foundation_capture.t',
    't/actionir_control_expansion_capture.t',
    't/actionir_control_attached_capture.t',
    't/actionir_control_single_capture.t',
    't/actionir_control_ifwhile_capture.t',
    't/actionir_control_switch_capture.t',
    't/diagnostic_output_perl_contract.t',
    't/actionir_control_output_capture.t',
    't/actionir_control_kind_capture.t',
    't/actionir_control_calls_capture.t',
    't/actionir_control_default_capture.t',
    't/actionir_default_object_capture.t',
    't/actionir_array_end_required_cold_probe.pl',
    't/actionir_array_end_required_probe.pl',
    't/actionir_array_receiver_required_cold_probe.pl',
    't/actionir_array_receiver_required_probe.pl',
    't/actionir_ast_optional_probe.pl',
    't/actionir_ast_optional_stable_probe.pl',
    't/actionir_control_attached_native_fixed.pl',
    't/actionir_control_calls_native_complete.pl',
    't/actionir_control_default_native.pl',
    't/actionir_control_expansion_native.pl',
    't/actionir_control_foundation_native.pl',
    't/actionir_control_ifwhile_native.pl',
    't/actionir_control_ifwhile_native_complete.pl',
    't/actionir_control_kind_native_complete.pl',
    't/actionir_control_output_native.pl',
    't/actionir_control_output_native_complete.pl',
    't/actionir_control_single_native.pl',
    't/actionir_control_switch_native.pl',
    't/actionir_default_object_native.pl',
    't/actionir_dropped_trim_cold_probe.pl',
    't/actionir_dropped_trim_probe.pl',
    't/actionir_flow_default_native.pl',
    't/actionir_flow_kind_native.pl',
    't/actionir_flow_required_native.pl',
    't/actionir_formal_trim_probe.pl',
    't/actionir_hash_index_required_cold_probe.pl',
    't/actionir_hash_index_required_probe.pl',
    't/actionir_hash_receiver_required_cold_probe.pl',
    't/actionir_hash_receiver_required_probe.pl',
    't/actionir_legacy_hash_kind_cold_probe.pl',
    't/actionir_legacy_hash_kind_probe.pl',
    't/actionir_method_kind_authority_probe.pl',
    't/actionir_method_kind_probe.pl',
    't/actionir_method_regex_undef_required_probe.pl',
    't/actionir_named_dispatch_probe.pl',
    't/actionir_package_flow_cold_probe.pl',
    't/actionir_package_flow_probe.pl',
    't/actionir_receiver_scalar_copy_probe.pl',
    't/actionir_scalar_receiver_required_cold_probe.pl',
    't/actionir_scalar_receiver_required_probe.pl',
    't/actionir_small_kind_probe.pl',
    't/actionir_small_kind_reference_probe.pl',
    't/actionir_small_kind_symbolic_probe.pl',
    't/actionir_source_assignment_kind_probe.pl',
    't/actionir_tracking_predicate_probe.pl',
    't/actionir_uniform_target_probe.pl',
)
PRIVATE_FACTORY_FIXTURE_CI_INSERTIONS = ((
    b'PERL5LIB= prove -Iperl t/actionir_raw_dependency_metadata.t t/actionir_raw_dependency_provenance.t t/actionir_nested_block_source_spans.t t/actionir_raw_dependency_compatibility.t\n',
    (
        b'\n'
        b'# PERL-PRIVATE-FACTORY-CAPTURE.7: exact supplied fixture admission.\n'
        b'private_factory_suites=(\n'
        b' t/actionir_method_input_captures.t\n'
        b' t/actionir_method_argument_source_frames.t\n'
        b' t/actionir_empty_expression_spans.t\n'
        b' t/actionir_ast_input_frames.t\n'
        b' t/actionir_ast_constructions.t\n'
        b' t/actionir_ast_parser.t\n'
        b' t/actionir_source_emissions.t\n'
        b' t/canonical_event_occurrence_order.t\n'
        b' t/actionir_nested_block_source_spans.t\n'
        b' t/actionir_compiler_source_membership.t\n'
        b' t/actionir_executable_source_membership.t\n'
        b' t/trace_actionir_method_lowering.t\n'
        b' t/trace_emit_context_bridge.t\n'
        b' docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.2.2.0.3.1.0-origin-fixture.t\n'
        b' t/actionir_event_input_grants.t\n'
        b' t/actionir_input_composition_acceptance.t\n'
        b' t/actionir_factory_capture.t\n'
        b' t/actionir_emit_context_capture.t\n'
        b' t/actionir_emit_context_capture_cold.t\n'
        b' t/actionir_contract_dependency_capture.t\n'
        b' t/actionir_contract_dependency_capture_cold.t\n'
        b' t/actionir_contract_factory_capture.t\n'
        b' t/actionir_contract_factory_capture_cold.t\n'
        b' t/actionir_method_default_capture.t\n'
        b' t/actionir_method_default_capture_cold.t\n'
        b' t/actionir_method_trim_capture.t\n'
        b' t/actionir_method_trim_capture_cold.t\n'
        b' t/actionir_method_inference_capture.t\n'
        b' t/actionir_method_inference_capture_cold.t\n'
        b' t/actionir_method_inline_capture.t\n'
        b' t/actionir_method_inline_capture_cold.t\n'
        b' t/actionir_method_block_component_capture.t\n'
        b' t/actionir_method_block_component_capture_cold.t\n'
        b' t/actionir_method_local_return_capture.t\n'
        b' t/actionir_method_local_return_capture_cold.t\n'
        b' t/actionir_method_block_value_capture.t\n'
        b' t/actionir_method_block_value_capture_cold.t\n'
        b' t/actionir_method_ast_hash_key_capture.t\n'
        b' t/actionir_method_ast_hash_key_capture_cold.t\n'
        b' t/actionir_method_ast_call_capture.t\n'
        b' t/actionir_method_ast_call_capture_cold.t\n'
        b' t/actionir_method_ast_array_end_capture.t\n'
        b' t/actionir_method_ast_array_end_capture_cold.t\n'
        b' t/uniform_binding_contract.t\n'
        b' t/actionir_method_ast_assignment_capture.t\n'
        b' t/actionir_method_ast_assignment_capture_cold.t\n'
        b' t/actionir_method_value_capture.t\n'
        b' t/actionir_method_value_capture_cold.t\n'
        b' t/actionir_method_slot_capture.t\n'
        b' t/actionir_method_slot_capture_cold.t\n'
        b' t/actionir_method_general_return_capture.t\n'
        b' t/actionir_method_general_return_capture_cold.t\n'
        b' t/actionir_method_assignment_required_capture.t\n'
        b' t/actionir_method_assignment_required_capture_cold.t\n'
        b' t/actionir_method_set_key_required_capture.t\n'
        b' t/actionir_method_set_key_required_capture_cold.t\n'
        b' t/actionir_method_push_required_capture.t\n'
        b' t/actionir_method_push_required_capture_cold.t\n'
        b' t/actionir_method_regex_undef_required_capture.t\n'
        b' t/actionir_method_regex_undef_required_capture_cold.t\n'
        b' t/actionir_receiver_scalar_copy.t\n'
        b' t/actionir_array_receiver_required_capture.t\n'
        b' t/actionir_scalar_receiver_required_capture.t\n'
        b' t/actionir_hash_receiver_required_capture.t\n'
        b' t/actionir_array_end_required_capture.t\n'
        b' t/actionir_hash_index_required_capture.t\n'
        b' t/actionir_package_flow_capture.t\n'
        b' t/actionir_dropped_trim_capture.t\n'
        b' t/actionir_small_kind_capture.t\n'
        b' t/actionir_uniform_target.t\n'
        b' t/actionir_method_kind_capture.t\n'
        b' t/actionir_source_assignment_kind_capture.t\n'
        b' t/actionir_ast_optional_capture.t\n'
        b' t/actionir_tracking_predicate_capture.t\n'
        b' t/actionir_formal_trim_capture.t\n'
        b' t/actionir_named_dispatch_capture.t\n'
        b' t/actionir_flow_required_capture.t\n'
        b' t/actionir_flow_kind_capture.t\n'
        b' t/actionir_flow_default_capture.t\n'
        b' t/actionir_control_foundation_capture.t\n'
        b' t/actionir_control_expansion_capture.t\n'
        b' t/actionir_control_attached_capture.t\n'
        b' t/actionir_control_single_capture.t\n'
        b' t/actionir_control_ifwhile_capture.t\n'
        b' t/actionir_control_switch_capture.t\n'
        b' t/diagnostic_output_perl_contract.t\n'
        b' t/actionir_control_output_capture.t\n'
        b' t/actionir_control_kind_capture.t\n'
        b' t/actionir_control_calls_capture.t\n'
        b' t/actionir_control_default_capture.t\n'
        b' t/actionir_default_object_capture.t\n'
        b')\n'
        b'private_factory_helpers=(\n'
        b' t/actionir_array_end_required_cold_probe.pl\n'
        b' t/actionir_array_end_required_probe.pl\n'
        b' t/actionir_array_receiver_required_cold_probe.pl\n'
        b' t/actionir_array_receiver_required_probe.pl\n'
        b' t/actionir_ast_optional_probe.pl\n'
        b' t/actionir_ast_optional_stable_probe.pl\n'
        b' t/actionir_control_attached_native_fixed.pl\n'
        b' t/actionir_control_calls_native_complete.pl\n'
        b' t/actionir_control_default_native.pl\n'
        b' t/actionir_control_expansion_native.pl\n'
        b' t/actionir_control_foundation_native.pl\n'
        b' t/actionir_control_ifwhile_native.pl\n'
        b' t/actionir_control_ifwhile_native_complete.pl\n'
        b' t/actionir_control_kind_native_complete.pl\n'
        b' t/actionir_control_output_native.pl\n'
        b' t/actionir_control_output_native_complete.pl\n'
        b' t/actionir_control_single_native.pl\n'
        b' t/actionir_control_switch_native.pl\n'
        b' t/actionir_default_object_native.pl\n'
        b' t/actionir_dropped_trim_cold_probe.pl\n'
        b' t/actionir_dropped_trim_probe.pl\n'
        b' t/actionir_flow_default_native.pl\n'
        b' t/actionir_flow_kind_native.pl\n'
        b' t/actionir_flow_required_native.pl\n'
        b' t/actionir_formal_trim_probe.pl\n'
        b' t/actionir_hash_index_required_cold_probe.pl\n'
        b' t/actionir_hash_index_required_probe.pl\n'
        b' t/actionir_hash_receiver_required_cold_probe.pl\n'
        b' t/actionir_hash_receiver_required_probe.pl\n'
        b' t/actionir_legacy_hash_kind_cold_probe.pl\n'
        b' t/actionir_legacy_hash_kind_probe.pl\n'
        b' t/actionir_method_kind_authority_probe.pl\n'
        b' t/actionir_method_kind_probe.pl\n'
        b' t/actionir_method_regex_undef_required_probe.pl\n'
        b' t/actionir_named_dispatch_probe.pl\n'
        b' t/actionir_package_flow_cold_probe.pl\n'
        b' t/actionir_package_flow_probe.pl\n'
        b' t/actionir_receiver_scalar_copy_probe.pl\n'
        b' t/actionir_scalar_receiver_required_cold_probe.pl\n'
        b' t/actionir_scalar_receiver_required_probe.pl\n'
        b' t/actionir_small_kind_probe.pl\n'
        b' t/actionir_small_kind_reference_probe.pl\n'
        b' t/actionir_small_kind_symbolic_probe.pl\n'
        b' t/actionir_source_assignment_kind_probe.pl\n'
        b' t/actionir_tracking_predicate_probe.pl\n'
        b' t/actionir_uniform_target_probe.pl\n'
        b')\n'
        b'log "checking complete private factory fixture inputs and syntax"\n'
        b'for private_factory_input in "${private_factory_suites[@]}" "${private_factory_helpers[@]}"; do\n'
        b' require_tracked_file "$private_factory_input"\n'
        b' perl -c -Iperl "$private_factory_input"\n'
        b'done\n'
        b'log "running complete supplied private factory regression population"\n'
        b'LINKEDSPEC_EVENT_ORDER_BASELINE=0 LINKEDSPEC_MEMBERSHIP_BASELINE=0 PERL5LIB= PERL5OPT= prove -Iperl "${private_factory_suites[@]}"\n'
    ),
),)

PERL_STORAGE_REPLACEMENTS = (
    (b"(( ${#perl_temp_owners[@]} == 27 )) ||\n",
     b"(( ${#perl_temp_owners[@]} == 29 )) ||\n"),
    (b' fail "tracked Perl temporary-allocation inventory drifted from 27 to ${#perl_temp_owners[@]}"\n',
     b' fail "tracked Perl temporary-allocation inventory drifted from 29 to ${#perl_temp_owners[@]}"\n'),
    (b"for owner in t/legacy_pathsearch_fallback.t t/nested_tree_readiness.t t/lua_legacy_temp_residue.t; do\n",
     b"for owner in t/legacy_pathsearch_fallback.t t/nested_tree_readiness.t t/lua_legacy_temp_residue.t t/codeblock_push_composition_perl.t t/knowledge_map_header_lists.t; do\n"),
    (b" '[perl-project-data-test] PASS: 27 Perl allocators, traces, and CLI workspaces stay on repository storage'\n",
     b" '[perl-project-data-test] PASS: 29 Perl allocators, traces, and CLI workspaces stay on repository storage'\n"),
)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def read_relative(path):
    candidate = Path(path)
    require(not candidate.is_absolute() and ".." not in candidate.parts,
            f"non-repository evidence path: {path}")
    resolved = (ROOT / candidate).resolve()
    resolved.relative_to(ROOT)
    return resolved.read_bytes()


def producing_commit(path):
    commit = git("log", "--diff-filter=A", "-1", "--format=%H", "--", path).decode().strip()
    require(len(commit) == 40, f"missing producing commit: {path}")
    return commit


def artifact_ci_stage(read=None):
    read = read_relative if read is None else read
    current_image_admissions(read)
    return _IMAGE_MODULE.SourceBackedCIStage(
        read(ARTIFACT_CI_TABLE), ARTIFACT_CI_TABLE_SHA256, ARTIFACT_CI_OWNER,
        ARTIFACT_CI_ACTIVATION, git, read)


def monitor_ci_stage(read=None):
    read = read_relative if read is None else read
    current_image_admissions(read)
    return _IMAGE_MODULE.SourceBackedCIStage(
        read(MONITOR_CI_TABLE), MONITOR_CI_TABLE_SHA256, MONITOR_CI_OWNER,
        MONITOR_CI_ACTIVATION, git, read)


def declaration_ci_stage(read=None):
    read = read_relative if read is None else read
    current_image_admissions(read)

    class DeclarationStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = DECLARATION_CI_SOURCES
        SUPPORT = DECLARATION_CI_SUPPORT

    return DeclarationStage(
        read(DECLARATION_CI_TABLE), DECLARATION_CI_TABLE_SHA256, DECLARATION_CI_OWNER,
        DECLARATION_CI_ACTIVATION, git, read)


def task_index_ci_stage(read=None):
    read = read_relative if read is None else read
    current_image_admissions(read)

    class TaskIndexStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = TASK_INDEX_CI_SOURCES
        SUPPORT = TASK_INDEX_CI_SUPPORT

    return TaskIndexStage(read(TASK_INDEX_CI_TABLE), TASK_INDEX_CI_TABLE_SHA256, TASK_INDEX_CI_OWNER,
                          TASK_INDEX_CI_ACTIVATION, git, read)


def owned_dart_ci_stage(read=None):
    read = owned_factory_source_stage().read_before if read is None else read
    current_image_admissions(read)
    class DartCIStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES, SUPPORT = DART_CI_SOURCES, DART_CI_SUPPORT

        def report(self):
            return dict(super().report(),
                source_stage='owned current CI bytes; activation identifies committed predecessor only')

    raw = json.dumps(DART_CI_ADMISSION, sort_keys=True).encode()
    stage = DartCIStage(raw, digest(raw), 'DART-STARTUP-READING.2.24.2',
                        PRODUCT_IMAGE_COMMIT, git, read)
    before = stage.before['tools/run_ci_local.sh']
    old = b' require_tracked_file tools/run_dart_local.sh\n bash "$REPO_ROOT/tools/run_dart_local.sh"\n'
    new = (b' require_tracked_file tools/run_dart_local.sh\n'
           b' require_tracked_file tools/test_dart_format_verification.py\n'
           b' bash "$REPO_ROOT/tools/run_python_project_data.sh" tools/test_dart_format_verification.py --complete\n')
    require(before.count(old) == 1, 'owned Dart CI entrypoint anchor')
    expected = before.replace(old, new, 1)
    for anchor, addition in (
            (b'perl -c -Iperl t/actionir_ast_parser.t\n',
             b'perl -c -Iperl t/primary_rewrite_source_locations.t\n'),
            (b'prove -Iperl t/actionir_ast_parser.t\n\n',
             b'log "running primary source occurrence regression suite"\n'
             b'require_tracked_file t/primary_rewrite_source_locations.t\n'
             b'prove -Iperl t/primary_rewrite_source_locations.t\n\n')):
        require(expected.count(anchor) == 1, 'owned primary CI source anchor')
        expected = expected.replace(anchor, anchor + addition, 1)
    require(expected == read('tools/run_ci_local.sh'), 'owned Dart CI entrypoint inverse mismatch')
    manifest = DART_CI_SOURCES[0]
    _storage_manifest_inverse(read(manifest), stage.before[manifest],
                              ('tools/factory_history.py', 'tools/test_dart_format_verification.py'),
                              'owned Dart CI manifest additions')
    return stage


def falsify_owned_dart_ci():
    read = owned_factory_source_stage().read_before
    stage = owned_dart_ci_stage(read)
    rejected = []
    for name in stage.SOURCES:
        actual = read(name)
        require(actual != stage.before[name], 'ineffective owned CI source transition')
        for label, candidate in (('appended', actual + b' '), ('missing', b''),
                                 ('prior', stage.before[name])):
            try:
                stage.restore(name, candidate)
            except ValueError as error:
                require(str(error) == 'unreviewed artifact CI source: ' + name,
                        'unrelated owned CI source rejection')
                rejected.append(name + ':' + label)
            else:
                raise ValueError('owned CI source corruption admitted')
    for name in stage.SOURCES + stage.SUPPORT:
        def corrupt(path):
            actual = read(path)
            return actual + b' ' if path == name else actual
        try:
            owned_dart_ci_stage(corrupt)
        except ValueError as error:
            kind = 'source' if name in stage.SOURCES else 'support'
            require(str(error) == f'unreviewed artifact CI {kind}: {name}',
                    'unrelated owned CI input rejection')
            rejected.append(name + ':input')
        else:
            raise ValueError('owned CI input corruption admitted')
    return rejected


FACTORY_SOURCE_IMAGES = (
    ('tools/test_generated_artifacts.py',
     '8efb83862f525a475db067e710c1ecf99c4f1c83a01df84a0448df3f77b229cc',
     'b29389a0d9523b88cb749668e56986e7a37a2d8e386a36eb8d67f87a4e9ff976'),
)
FACTORY_SOURCE_SUPPORT = (
    ('doctrine/generated_artifacts/private_factory_observations.json',
     '4541f222d753bd3975d4f4768f1db9fa461ccc77140b1f5d5cea9d5f57327986'),
    ('.gitignore', '771c854482c60b4674e95fefcf09900672d8064d62bc9fbfbe59be527396ed67'),
)


OFFLINE_CARRIER_PREIMAGE = '3f567b6825fb61e2051595f41ee853852e3c412a'
OFFLINE_CARRIER_IMAGES = {
    'rust/linkedspec-runtime/tests/inter_match_gap_capture_contract.rs': ('source', '97b18f68a7bf1948ea1819b87118e178a230ca775b4096c44e33324ea77ed569'),
    'rust/linkedspec-runtime/tests/progressive_span_dispatch_contract.rs': ('source', '5352be65b310d2010ed0e78799f9ef164fb2b9d74751323561d0579671047d68'),
    'rust/linkedspec-runtime/tests/recursive_observation_contract.rs': ('source', 'bfe23c82cb20b3e1bdafa8544724dbb7cb1633b1c90e686a74d164b47bc6d4ac'),
    'rust/linkedspec-runtime/tests/staged_ast_enrichment_contract.rs': ('source', '1a24a0457917447dac2eb9f33a64b54e9a0fbdcf7dfcee45af77c7389ab2f5bf'),
    'tools/check_staged_diagnostic_adoption_sources.py': ('source', 'a0bc44480260c806793d70131f9468f33f29f355730f68e3ebbbaec721a45ee0'),
    'tools/probe_staged_diagnostic_carriers.sh': ('support', '731b9564a29cc4aca20ed12aca6c052e9df731c1bdd13cad5539ad111f47a3a5'),
}


def offline_carrier_history(read, *paths):
    """Verify offline carrier repairs before replaying their exact Git preimages."""
    def previous(path):
        contents = read(path)
        if path not in paths:
            return contents
        kind, fingerprint = OFFLINE_CARRIER_IMAGES[path]
        require(digest(contents) == fingerprint, f'unreviewed artifact CI {kind}: {path}')
        return git('show', f'{OFFLINE_CARRIER_PREIMAGE}:{path}')
    return previous


PERL_MARKER_DISPATCH_BASE = 'e9151ecae08afa3e303ccbf24f07b83904822a36'
PERL_MARKER_DISPATCH_IMAGES = {
    'perl/LinkedSpec/StagedASTEnrichment.pm': '0748c85796710b8887cf20b37b093054d172b5cdef14eca6f9db246e412110ce',
    'tools/check_staged_diagnostic_adoption_sources.py': '6bf09affcbb1059e03bca69550355c216d71be8a34b749d9cce5ade3017e3f5c',
}


def perl_marker_dispatch_history(read, path):
    """Verify the marker compatibility repair before serving its committed preimage."""
    def previous(name):
        contents = read(name)
        if name != path:
            return contents
        require(digest(contents) == PERL_MARKER_DISPATCH_IMAGES[path],
                'unreviewed artifact CI source: ' + path)
        return git('show', f'{PERL_MARKER_DISPATCH_BASE}:{path}')
    return previous


def owned_staged_diagnostic_admission_stage(read=None):
    """Check current diagnostic wiring before exposing the committed CI predecessor."""
    read = read_relative if read is None else read
    read = offline_carrier_history(read, 'tools/probe_staged_diagnostic_carriers.sh')
    current_image_admissions(read)

    class DiagnosticStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = (
            'tools/run_ci_local.sh',
            'doctrine/project_data_storage/perl_temporary_owners.json',
            'doctrine/project_data_storage/python_temporary_owners.json',
        )
        SUPPORT = (
            'tools/probe_staged_diagnostic_carriers.sh',
            'tests/fixtures/staged_diagnostic_carrier_cases.json',
            'tools/check_staged_diagnostic_carriers.py',
            'tools/test_staged_diagnostic_carriers.py',
        )

        def report(self):
            return dict(super().report(), support=self.data['support'],
                source_stage='owned staged diagnostic CI and allocator registration',
                scope='Exact wiring only; earlier constructor sources and historical outcomes retained; live runtime proof separate')

    data = dict(version=1, owner='DART-STARTUP-READING.2.17.3',
        activation_commit='b3dca2ae6eccc4eadb0fa4d7c155b50dcf3bc3a2',
        sources=[
            dict(path='tools/run_ci_local.sh',
                 before_sha256='f50ff9cf0d63da3c17860061142150474f9eeeb3ea59a0f8d64677f020c07131',
                 current_sha256='b6a6a19be0a748963508f0b2dffdc38a783b9f5cb53f7ee46de660385756fcf9'),
            dict(path='doctrine/project_data_storage/perl_temporary_owners.json',
                 before_sha256='354950181e4fe1a44aaeae72819915121e47417c9c7e839f94900d50859ce7fb',
                 current_sha256='f7fd03817e5c7b3ecd7367582273c708f8e1335a4a8d643519ccce198553688a'),
            dict(path='doctrine/project_data_storage/python_temporary_owners.json',
                 before_sha256='79cfe56d61921900bdb3fd2f9b241d3aa075652a0446afcf001ac1c674e3a215',
                 current_sha256='08fa3964e9cdd9218affa3c8d08596433afaab83fab7d5d04fd21b4e621a8e0c'),
        ],
        support=[
            dict(path='tools/probe_staged_diagnostic_carriers.sh',
                 sha256='6636129778d9399dce754191c005bcd342004ffcd6dce168e37d9c6547336bbe'),
            dict(path='tests/fixtures/staged_diagnostic_carrier_cases.json',
                 sha256='c057867b5ca75476ef3ef6cd343b97b770774740acc753a1555b7f1d56852b6b'),
            dict(path='tools/check_staged_diagnostic_carriers.py',
                 sha256='3066a4b54fbcc349fe7a42cb75c1d89bd1b1823a1c890f64b543e18dc8371bbc'),
            dict(path='tools/test_staged_diagnostic_carriers.py',
                 sha256='2cb596920d66bf6c416f2ed30906176c7de89e504385f6fbe3c4b4e80a8e439f'),
        ])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = DiagnosticStage(raw, digest(raw), data['owner'],
                            data['activation_commit'], git, read)
    expected = stage.before['tools/run_ci_local.sh']
    registrations = (
        't/staged_diagnostic_byte_limits_perl.t',
        'rust/linkedspec-runtime/tests/staged_diagnostic_byte_limits.rs',
        'dart/test/staged_diagnostic_byte_limits_test.dart',
        'julia/test/staged_diagnostic_byte_limits_test.jl',
        'lua/test/staged_diagnostic_byte_limits_test.lua',
        'tools/probe_staged_diagnostic_carriers.sh',
        'tools/probe_staged_diagnostic_carriers.pl',
        'tools/probe_staged_diagnostic_carriers.lua',
        'tools/probe_staged_diagnostic_carriers.jl',
        'tools/probe_staged_diagnostic_carriers.dart',
        'tools/staged_diagnostic_carrier_dart_support.dart',
        'rust/linkedspec-runtime/examples/probe_staged_diagnostic_carriers.rs',
        'rust/linkedspec-runtime/examples/support/staged_diagnostic_carriers.rs',
        'tools/check_staged_diagnostic_carriers.py',
        'tools/check_staged_diagnostic_adoption_sources.py',
        'tools/test_staged_diagnostic_carriers.py',
        'tools/check_staged_diagnostic_bytes.py',
        'tools/test_staged_diagnostic_bytes.py',
        'tests/fixtures/staged_diagnostic_carrier_cases.json',
    )
    anchor = b'require_tracked_file lua/test/staged_ast_enrichment_contract_test.lua\n'
    require(expected.count(anchor) == 1, 'diagnostic CI registration anchor')
    addition = ''.join('require_tracked_file ' + path + '\n' for path in registrations).encode()
    expected = expected.replace(anchor, anchor + addition, 1)
    anchor = b'log "checking backend-neutral staged-AST enrichment contract"\n'
    addition = (b'log "checking hard diagnostic limits through all normal carriers and independent falsifiers"\n'
                b'bash tools/probe_staged_diagnostic_carriers.sh\n\n')
    require(expected.count(anchor) == 1, 'diagnostic CI producer anchor')
    expected = expected.replace(anchor, addition + anchor, 1)
    commands = (
        ('PERL5LIB= prove -Iperl t/staged_ast_enrichment_perl_contract.t',
         'PERL5LIB= prove -Iperl t/staged_diagnostic_byte_limits_perl.t'),
        ('cargo test --manifest-path rust/Cargo.toml -p linkedspec-runtime --test staged_ast_enrichment_contract',
         'cargo test --manifest-path rust/Cargo.toml -p linkedspec-runtime --test staged_diagnostic_byte_limits'),
        ('(cd dart && bash ../tools/run_dart_project_data.sh test --reporter failures-only test/staged_ast_enrichment_contract_test.dart)',
         '(cd dart && bash ../tools/run_dart_project_data.sh test --reporter failures-only test/staged_diagnostic_byte_limits_test.dart)'),
        ('bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no julia/test/staged_ast_enrichment_contract_test.jl',
         'bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no julia/test/staged_diagnostic_byte_limits_test.jl'),
        ('bash tools/run_lua_project_data.sh puc lua/test/staged_ast_enrichment_contract_test.lua',
         'bash tools/run_lua_project_data.sh puc lua/test/staged_diagnostic_byte_limits_test.lua'),
        ('bash tools/run_lua_project_data.sh luajit lua/test/staged_ast_enrichment_contract_test.lua',
         'bash tools/run_lua_project_data.sh luajit lua/test/staged_diagnostic_byte_limits_test.lua'),
    )
    for original, added in commands:
        anchor = (original + '\n').encode()
        require(expected.count(anchor) == 1, 'diagnostic native CI anchor: ' + original)
        expected = expected.replace(anchor, anchor + (added + '\n').encode(), 1)
    require(expected == read('tools/run_ci_local.sh'), 'diagnostic CI exact insertion mismatch')
    for name, additions in (
            (DiagnosticStage.SOURCES[1], ('t/eager_diagnostic_operands_perl.t',)),
            (DiagnosticStage.SOURCES[2], ('tools/test_staged_diagnostic_bytes.py',
                                         'tools/test_staged_diagnostic_carriers.py'))):
        _storage_manifest_inverse(read(name), stage.before[name], additions,
                                  'diagnostic temporary-owner additions: ' + name)
    return stage


def perl_ptchange_storage_predecessor(read):
    """Expose the exact temporary-owner manifest before the ptchange registration."""
    manifest = read(PERL_STORAGE_MANIFEST)
    ptchange_owner = b'    "t/ptchange.t",\n'
    previous_manifest = manifest.replace(ptchange_owner, b'', 1)
    require(manifest.count(ptchange_owner) == 1 and
            digest(previous_manifest) == 'f7fd03817e5c7b3ecd7367582273c708f8e1335a4a8d643519ccce198553688a',
            'unreviewed artifact CI source: ' + PERL_STORAGE_MANIFEST)
    def preceding(path):
        return previous_manifest if path == PERL_STORAGE_MANIFEST else read(path)
    return preceding


def owned_current_constructor_admission_stage(read=None):
    """Compose current diagnostic admission above the unchanged constructor stage."""
    read = read_relative if read is None else read
    diagnostic = owned_staged_diagnostic_admission_stage(perl_ptchange_storage_predecessor(read))
    constructor = owned_constructor_admission_stage(diagnostic.read_before)
    constructor.staged_diagnostic_admission = diagnostic
    return constructor


def owned_constructor_admission_stage(read=None):
    """Expose the prior CI and owner manifest after checking this exact candidate."""
    read = read_relative if read is None else read
    current_image_admissions(read)
    activation = '6d79b3cbb315075bef57883e5bd37bcc5424aab9'

    class ConstructorStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = ('tools/run_ci_local.sh', PERL_STORAGE_MANIFEST)
        SUPPORT = ('dart/test/hash_constructor_splice_test.dart',
                   'dart/test/fixtures/hash_constructor_splice_contract.json',
                   'tools/probe_dart_hash_splice.dart')

        def report(self):
            return dict(super().report(), support=self.data['support'],
                source_stage='owned constructor admission; activation identifies committed preimages only',
                scope='Exact CI registration and three owner declarations; historical runtime results unchanged')

    data = dict(version=1, owner='DART-STARTUP-READING.2.11.3',
        activation_commit=activation,
        sources=[
            dict(path='tools/run_ci_local.sh',
                 before_sha256='3808b22529d3179c7432add2565e7daf4231a5df48d8ef80dd1da09f6aae42f5',
                 current_sha256='f50ff9cf0d63da3c17860061142150474f9eeeb3ea59a0f8d64677f020c07131'),
            dict(path=PERL_STORAGE_MANIFEST,
                 before_sha256=PERL_STORAGE_MANIFEST_AFTER,
                 current_sha256='354950181e4fe1a44aaeae72819915121e47417c9c7e839f94900d50859ce7fb')],
        support=[dict(path=name, sha256=identity) for name, identity in (
            (ConstructorStage.SUPPORT[0], 'cb5eeea6190b4a25f96efe0c39c983bc954247e32fb3ce7f8272fed4894385cb'),
            (ConstructorStage.SUPPORT[1], '58ad8c2f9d74a16f58495de0ee40c56c42e39199cfbe61f3422c572f08e79b0d'),
            (ConstructorStage.SUPPORT[2], '5ae28310c08551749d8776a4e3b124ed41b80524b5ecf2e5ac61d38d2aa753c0'))])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = ConstructorStage(raw, digest(raw), data['owner'], activation, git, read)
    before = stage.before['tools/run_ci_local.sh']
    anchor = b'require_tracked_file tools/run_dart_project_data.sh\n'
    addition = (b'require_tracked_file dart/test/hash_constructor_splice_test.dart\n'
                b'require_tracked_file dart/test/fixtures/hash_constructor_splice_contract.json\n'
                b'require_tracked_file tools/probe_dart_hash_splice.dart\n')
    require(before.count(anchor) == 1, 'constructor CI input anchor')
    expected = before.replace(anchor, anchor + addition, 1)
    anchor = b'log "running exact Julia typed source-location value and projection admission consumer"\n'
    addition = (b'log "running exact Dart hash constructor splice admission"\n'
                b'(cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 --reporter failures-only test/hash_constructor_splice_test.dart)\n\n')
    require(expected.count(anchor) == 1, 'constructor CI invocation anchor')
    require(expected.replace(anchor, addition + anchor, 1) == read('tools/run_ci_local.sh'),
            'constructor CI exact insertion mismatch')
    _storage_manifest_inverse(read(PERL_STORAGE_MANIFEST), stage.before[PERL_STORAGE_MANIFEST],
        ('t/mixed_marker_control_perl.t', 't/mixed_value_if_while_perl.t',
         't/mixed_value_switch_perl.t'), 'constructor Perl owner additions')
    return stage


def owned_dart_post_constructor_stage(read=None):
    """Retain committed interpreter repairs above the constructor checkpoint."""
    read = read_relative if read is None else read
    images = current_image_admissions(read)
    name = DART_SIGNED_SOURCE
    transitions = (
        ('DART-STARTUP-READING.2.12.2', '1b47851e4abfcdf9865b23ebc513a619879c6046',
         'f4ef92322181427a1b3cf068f93e18c5f0e1dad7',
         'f24ae802cfe8e8b2c386742ae6f3f2709e7d815c419e00acb019f594d5b3617e',
         '96ff68e119047df0258b1c8ed1c33903ae6329d0cd8c8fab42ed9d808a577b70'),
        ('DART-STARTUP-READING.2.13.2', '8bf09cc990dff37c40fff28a0be7db3f95b862d3',
         '38309220affcfbc6b6e726c1d8eac23215482240',
         '96ff68e119047df0258b1c8ed1c33903ae6329d0cd8c8fab42ed9d808a577b70',
         '9c9054177a71402699cb3dd0b6530e7eb6ee22e342ebb88dd7860fd1db48dcb6'),
        ('DART-STARTUP-READING.2.14.1', '38309220affcfbc6b6e726c1d8eac23215482240',
         '77e7f64c6420460ddf02909868adac4d654b6a7d',
         '9c9054177a71402699cb3dd0b6530e7eb6ee22e342ebb88dd7860fd1db48dcb6',
         '5b7a89a7c3bb942797858a562c9e4ab5eb68a03fac397db800c70ea061920f35'),
        ('DART-STARTUP-READING.2.15.1', '77e7f64c6420460ddf02909868adac4d654b6a7d',
         '2700aaff97f6ca14b526a35be733ad525774cc42',
         '5b7a89a7c3bb942797858a562c9e4ab5eb68a03fac397db800c70ea061920f35',
         'f4a1738b636fc79010d77b14c41153499fa68b3a9633e87c8c13158f5bd4ba00'),
        ('DART-STARTUP-READING.2.15.3.1', '2296a4eb7e7b8647aabad9b220af240dfae5ead9',
         '8b72c83ecc88cc67e4f0d0caff6b20830fc264df',
         'f4a1738b636fc79010d77b14c41153499fa68b3a9633e87c8c13158f5bd4ba00',
         '95fa497113b45d815a0cf8aea603071729da39bc0bc36d73eb1e484d9bdb24c9'),
        ('JULIA-STARTUP-READING.2.16.9.5', 'e9fadb8db2c62230fc779a70c7c87d1b0a32f88a',
         'cfc9855dcaaf355f771e47c8cbb9367915f40701',
         '95fa497113b45d815a0cf8aea603071729da39bc0bc36d73eb1e484d9bdb24c9',
         '89413afd2d3b11244a160c53e77de943daa41de4fd242b8e093373e9c4dee3e7'),
        ('JULIA-STARTUP-READING.2.16.9.7', 'efa61521f517da203e954f1cd8d79b2d2061fb53',
         '9d6a307a49a63c6040358cb2c5ec638453974b39',
         '89413afd2d3b11244a160c53e77de943daa41de4fd242b8e093373e9c4dee3e7',
         '80b1b491d0677cc31f6fde868e06b7ce7c77039f5a5a2366e48d3bbd5189dc9d'),
        ('JULIA-STARTUP-READING.2.16.8.5.6', '570c0af61b5131a6c55e99984582f3f52bf8fed4',
         '7d0aacd704363eff3c15088b7363a2071d5d4a5b',
         '80b1b491d0677cc31f6fde868e06b7ce7c77039f5a5a2366e48d3bbd5189dc9d',
         '4e6b8ad37c2f91d0bd1317c867715868567cf43647ca4a4943afde25e1ebb35f'),
        ('SESSION-STARTUP-READING.27.2.10.4.2', '5c2dcdfc7a7c5a41bbcbfd95264b98602caba064',
         '7b155043adcfc2bf4c5d7d19b295d6397298cedc',
         '4e6b8ad37c2f91d0bd1317c867715868567cf43647ca4a4943afde25e1ebb35f',
         '630a572e544b032e098bb3e5bd56e4f35bb10b9ea5e0471b146299d0306debe1'),
        ('SESSION-STARTUP-READING.27.2.10.7.1', 'a3c3a8d6bb149645ef610284ff10b877d3b97d9d',
         'df88ef85676962558f078c980c369ab0a0a4d52d',
         '630a572e544b032e098bb3e5bd56e4f35bb10b9ea5e0471b146299d0306debe1',
         '96d870c220d05736e4a14bd57e0935427e84ec617accfff45b55326ece7d0e42'),
        ('JULIA-STARTUP-READING.2.16.11.1', 'a75346bd0dd78981da6b7a5828ebe01acf496ef1',
         '6ba1da2df31d2731efe77256a160966b160f0331',
         '96d870c220d05736e4a14bd57e0935427e84ec617accfff45b55326ece7d0e42',
         'c173071208e9d9611936c6968e831b771375d834a7e63d947b62b83f1cf23d9f'),
        ('SESSION-STARTUP-READING.55.2.4', '7a2492dc74402dc96418348e102e9f124d033ce2',
         '0e3c60829afe8670dd9d23e00e0129b3e2902f63',
         'c173071208e9d9611936c6968e831b771375d834a7e63d947b62b83f1cf23d9f',
         'a5f3d57d99642c167915463dd3440536ab95bd1c4fbef21dcbd09550b811c059'),
        ('SESSION-STARTUP-READING.58.2.3', '7973d48fa401687c766c3f54b69cca711735d520',
         '1833513ae6307857e86f5efe9af5f60e0f38689c',
         'a5f3d57d99642c167915463dd3440536ab95bd1c4fbef21dcbd09550b811c059',
         '3b85fde66776bd0a7188945a28891fdf056a974bc99938192b380d7f0ea3eb4b'),
        ('SESSION-STARTUP-READING.58.2.8.1', 'b9eda7d108a9ff211c40371aa6ebd313041843bd',
         'd575a21e96189ecdf73a8bbfd9d1b6a7d7d3d170',
         '3b85fde66776bd0a7188945a28891fdf056a974bc99938192b380d7f0ea3eb4b',
         'd83264f4d9a57bf8cf93ed0db7ac029aedb11314ecd7a6aa1f20c4f86998e3ee'),
        ('SESSION-STARTUP-READING.59.3.1', '30afe23f599fe92c50c11d7e90268df90a3e6241',
         '73dcfea0d4805a2aefefb5f00cbf4cf0701fe28b',
         'd83264f4d9a57bf8cf93ed0db7ac029aedb11314ecd7a6aa1f20c4f86998e3ee',
         'b712ab775027f97085f1a23595a0cbbb117b52613068712435c3ace0adbef5b2'),
        ('SESSION-STARTUP-READING.59.5', '31210d95803d62a359e15236e89b1d49884a4337',
         '0cce7be20a4ab2e868154302acd4049f17003d46',
         'b712ab775027f97085f1a23595a0cbbb117b52613068712435c3ace0adbef5b2',
         '60dc7d3852182f985598a5cd399e161975ff2e73b4c115acfb74b5cf8cf9d186'),
    )

    class RuntimeStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES, SUPPORT = (name,), ()

        def report(self):
            return dict(super().report(), committed_transitions=[
                dict(owner=owner, activation_commit=parent, source_commit=commit,
                     before_sha256=before, current_sha256=after)
                for owner, parent, commit, before, after in transitions],
                source_stage='committed interpreter successors above the constructor image',
                scope='Source identities only; no historical runtime replay or unrelated defect closure')

    activation = '6d79b3cbb315075bef57883e5bd37bcc5424aab9'
    current_activation = transitions[-1][2]
    data = dict(version=1, owner='DART-STARTUP-READING.2.17.3',
        activation_commit=activation,
        sources=[dict(path=name, before_sha256=transitions[0][3],
                      current_sha256=transitions[-1][4])], support=[])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = RuntimeStage(raw, digest(raw), data['owner'], activation, git, read)
    previous = stage.before[name]
    for _, parent, commit, before, after in transitions:
        require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                'post-constructor runtime parent mismatch')
        require(git('merge-base', commit, current_activation).strip() == commit.encode(),
                'post-constructor runtime is outside the activation ancestry')
        require(images.image(parent, name, before) == previous,
                'post-constructor runtime predecessor mismatch')
        previous = images.image(commit, name, after)
    require(images.image(current_activation, name, transitions[-1][4]) == previous
            and previous == read(name), 'post-constructor runtime image mismatch')
    return stage


def owned_dart_matching_successor_stage(read=None):
    """Verify the current matcher and preserve the original Pattern image."""
    read = read_relative if read is None else read
    images = current_image_admissions(read)
    name = 'dart/lib/src/runtime/matching.dart'
    transitions = (
        ('DART-STARTUP-READING.2.16.1', '8b72c83ecc88cc67e4f0d0caff6b20830fc264df',
         '43854712beb2c6991741b13d30c5fb2e8498c772',
         '9bb2dd6d9bb785b9a8a2b21dbe6473cfd222d4941f258be46104f430a071ed8d',
         'fba2350d4916556b540e45959fdb125e0502adbd33a905677aa0f645f1172cb7'),
        ('DART-STARTUP-READING.2.28.1', '43854712beb2c6991741b13d30c5fb2e8498c772',
         'aaad14ba7f3c4e588ce0de2b5520695cb20d7914',
         'fba2350d4916556b540e45959fdb125e0502adbd33a905677aa0f645f1172cb7',
         '4961264c735421dc88f1a00f499b2525dd5efd13d0a906682a593b6641b66f89'),
        ('DART-STARTUP-READING.2.29.1', 'aaad14ba7f3c4e588ce0de2b5520695cb20d7914',
         'c2aacd954bf1072b5428aeb34ba70c1f57744606',
         '4961264c735421dc88f1a00f499b2525dd5efd13d0a906682a593b6641b66f89',
         'ab42a605f852db41b9709cf710f64c7a7d0621a6851105805dce3be003de95b3'),
        ('SESSION-STARTUP-READING.57.6.2', '0f77d0dc1ed8fb72cd5462b7709593f9fa8af61d',
         '7186055aa77af3dd78ef0b014495b75755738d25',
         'ab42a605f852db41b9709cf710f64c7a7d0621a6851105805dce3be003de95b3',
         '12d952adba2d2b04916971adf7d39eab01fbc23f57e70eabb89d4fc3fc094e95'),
        ('SUPPORTING-SOURCE-READING.2.3.2', 'b24353b102040b50565da6ca4a64d8f3da8f4a9f',
         'e5e429c85ec798948f27bff645162c9f62ddcfff',
         '12d952adba2d2b04916971adf7d39eab01fbc23f57e70eabb89d4fc3fc094e95',
         '55295cac556f4c25d0c06449f745b91f1f968aa4ed5bfe07bf185d27f1503aa8'),
        ('SUPPORTING-SOURCE-READING.2.3.3', '2c5acf0501a37101e971c142e00d99f03802418d',
         '291e2e00de822ab47b96418524018af8c565c6f4',
         '55295cac556f4c25d0c06449f745b91f1f968aa4ed5bfe07bf185d27f1503aa8',
         '6e34d151706d4d5772ed216d927e8dcbd73123a960bf686b3bbe6e95cb95f945'),
        ('SUPPORTING-SOURCE-READING.2.5', 'def6cf5029654d97cc10d05475d7f4cc6f4ead65',
         '67e3a45f06de85404f9f43945634c252ad8e01b7',
         '6e34d151706d4d5772ed216d927e8dcbd73123a960bf686b3bbe6e95cb95f945',
         '10c0602824370898f997fadf836f27474c0414d2bf752ef394047ea63d6085cf'),
        ('SUPPORTING-SOURCE-READING.2.7', '67e3a45f06de85404f9f43945634c252ad8e01b7',
         '6c707affb68cb3a3237f16b19e0e8613fd609b35',
         '10c0602824370898f997fadf836f27474c0414d2bf752ef394047ea63d6085cf',
         'f21a7d359cc03f4f8a3423ffec928eab41d4ac2caeccb70966086512637e57ad'),
        ('SUPPORTING-SOURCE-READING.2.14', '6c707affb68cb3a3237f16b19e0e8613fd609b35',
         'c0044168d7a2b8fb2984d210ed26db79c4b13f62',
         'f21a7d359cc03f4f8a3423ffec928eab41d4ac2caeccb70966086512637e57ad',
         '5c72999f343cce45e053f53b6ba892824685d626e0c60a0b259733958c030f1e'),
    )

    current_sha256 = 'b17af46ab09b53969258bdd51a48b42b4a41046de757ecbcb97313459ff5b16f'

    class MatchingStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES, SUPPORT = (name,), ()

        def report(self):
            return dict(super().report(), committed_transitions=[
                dict(owner=owner, activation_commit=parent, source_commit=commit,
                     before_sha256=before, current_sha256=after)
                for owner, parent, commit, before, after in transitions],
                current_transition=dict(owner='SESSION-STARTUP-READING.58.3',
                    activation_commit=RECEIVER_CLOSEOUT_IMAGE,
                    before_sha256=transitions[-1][4], current_sha256=current_sha256),
                source_stage='matcher successors above the Pattern image',
                scope='Source identities only; no historical runtime replay or broader regex admission')

    current_activation = 'c0044168d7a2b8fb2984d210ed26db79c4b13f62'
    data = dict(version=1, owner='DART-STARTUP-READING.2.17.3',
        activation_commit=PRODUCT_IMAGE_COMMIT,
        sources=[dict(path=name, before_sha256=transitions[0][3],
                      current_sha256=current_sha256)], support=[])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = MatchingStage(raw, digest(raw), data['owner'], PRODUCT_IMAGE_COMMIT, git, read)
    previous = stage.before[name]
    for _, parent, commit, before, after in transitions:
        require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                'matching successor parent mismatch')
        require(git('merge-base', commit, current_activation).strip() == commit.encode(),
                'matching successor is outside the activation ancestry')
        require(images.image(parent, name, before) == previous,
                'matching successor predecessor mismatch')
        previous = images.image(commit, name, after)
    require(images.image(current_activation, name, transitions[-1][4]) == previous
            and images.image(RECEIVER_CLOSEOUT_IMAGE, name, transitions[-1][4]) == previous,
            'matching successor predecessor mismatch at receiver closeout')
    return stage


def owned_current_dart_runtime_successor_stage(read=None):
    """Expose the unchanged earlier runtime successor stage after current admission."""
    current = owned_dart_post_constructor_stage(read)
    previous = owned_dart_runtime_successor_stage(current.read_before)
    previous.current_successor = current
    return previous


def owned_dart_runtime_successor_stage(read=None):
    """Keep committed observer/control/hash repairs above the old runtime image."""
    read = read_relative if read is None else read
    images = current_image_admissions(read)
    name = DART_SIGNED_SOURCE
    transitions = (
        ('DART-STARTUP-READING.2.8.1', 'fda2020a3ef6e2269753a8e6e0a7b1276e28d133',
         '2119a1c9bfb41fc7b1765150dd9cd439a1b3db79',
         '0d06125ec496aede358d23806ac32c0598bb2c00a86ac7386b0bee73d64d1f0b',
         'fbf15ad710d86b462288b527c4e1afb6f6d7584ed9828d4dcb02b55b01001c97'),
        ('DART-STARTUP-READING.2.9.1', '2119a1c9bfb41fc7b1765150dd9cd439a1b3db79',
         'cd780538349471bb7c740771b18c99d9db776751',
         'fbf15ad710d86b462288b527c4e1afb6f6d7584ed9828d4dcb02b55b01001c97',
         'f8c4daa87bcbb1a06fc1fcd9948143a7e5d3ac8d0ee648f62a6aa81639de0868'),
        ('DART-STARTUP-READING.2.11.2', 'e3850691bc93885361a6379f080885a1e306d0f8',
         '6d79b3cbb315075bef57883e5bd37bcc5424aab9',
         'f8c4daa87bcbb1a06fc1fcd9948143a7e5d3ac8d0ee648f62a6aa81639de0868',
         'f24ae802cfe8e8b2c386742ae6f3f2709e7d815c419e00acb019f594d5b3617e'))

    class RuntimeStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES, SUPPORT = (name,), ()

        def report(self):
            return dict(super().report(), committed_transitions=[
                dict(owner=owner, activation_commit=parent, source_commit=commit,
                     before_sha256=before, current_sha256=after)
                for owner, parent, commit, before, after in transitions],
                source_stage='committed runtime successors above the unchanged e007 image',
                scope='Exact source identities only; all historical executions and controls retained')

    data = dict(version=1, owner='DART-STARTUP-READING.2.11.3',
        activation_commit=PRODUCT_IMAGE_COMMIT,
        sources=[dict(path=name, before_sha256=transitions[0][3],
                      current_sha256=transitions[-1][4])], support=[])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = RuntimeStage(raw, digest(raw), data['owner'], PRODUCT_IMAGE_COMMIT, git, read)
    previous = stage.before[name]
    for _, parent, commit, before, after in transitions:
        require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                'Dart runtime successor parent mismatch')
        require(images.image(parent, name, before) == previous,
                'Dart runtime successor predecessor mismatch')
        previous = images.image(commit, name, after)
    require(previous == read(name), 'Dart runtime successor committed image mismatch')
    return stage


def falsify_current_source_stage(stage_factory, read_input=None):
    stage = stage_factory(read_input)
    rejected = []
    for name in stage.SOURCES:
        actual = stage.read(name)
        for label, candidate in (('appended', actual + b' '), ('missing', b''),
                                 ('prior', stage.before[name])):
            try:
                stage.restore(name, candidate)
            except ValueError as error:
                require(str(error) == 'unreviewed artifact CI source: ' + name,
                        'unrelated current source rejection')
                rejected.append(name + ':' + label)
            else:
                raise ValueError('current source corruption admitted')
    for name in stage.SOURCES + stage.SUPPORT:
        def corrupt(path):
            actual = (stage.read if read_input is None else read_input)(path)
            return actual + b' ' if path == name else actual
        try:
            stage_factory(corrupt)
        except ValueError as error:
            kind = 'source' if name in stage.SOURCES else 'support'
            require(str(error) == f'unreviewed artifact CI {kind}: {name}',
                    'unrelated current input rejection')
            rejected.append(name + ':input')
        else:
            raise ValueError('current input corruption admitted')
    return rejected


def owned_staged_diagnostic_source_stage(read=None):
    """Preserve the historical staged inputs beneath exact hard-cap adoption."""
    read = read_relative if read is None else read
    read = perl_marker_dispatch_history(read, 'perl/LinkedSpec/StagedASTEnrichment.pm')
    read = offline_carrier_history(read, 'rust/linkedspec-runtime/tests/staged_ast_enrichment_contract.rs')
    images = current_image_admissions(read)
    sources = (
        ('capability_conformance/staged_ast_enrichment_contract.json',
         '578cd031fed01bb8d968a2b536e0d67430317c617a8296edb6c1beb5031bd882',
         'bab19d686c58041f42bb48b22b91c94959c1dd0a433d58e4a0dbc1a7adf25054'),
        ('dart/lib/src/runtime/staged_ast_enrichment.dart',
         'd1c8de14ec76eacab1f237435e8f6e0c807e5849ed5a4dba10a79af0514d2f48',
         '9f151b630a285f8ab66edf866c8c429b4048e7e5fcc9c0e5d640bb2eac975ab0'),
        ('dart/test/staged_ast_enrichment_contract_test.dart',
         'b790a8b329d2f3b95607f2e26138202151575df5e02e837f998433e8da495f00',
         '04fcde61f9602e7aa7bb59febcaedd31a7f7497cb5a2c302a259844d7bf7cc3d'),
        ('julia/src/runtime/StagedAstEnrichment.jl',
         '679b231e6db72135ac624cb4cc7aa3298d8b7dcccbe30399069178d68f8cecd3',
         '9bc87519c530811e14618a2b5f38a2849a1a2399cfa93f17663a12690a1668c2'),
        ('julia/test/staged_ast_enrichment_contract_test.jl',
         '0caa4731f7507dcedc177598204fba70d6c81a17aef323539dcc3388da140fc0',
         '4b0ad3b08a3271984ad7c319c749dfc6a47aec26ea8fda12ec2692d4d8205086'),
        ('lua/src/linkedspec/staged_ast_enrichment.lua',
         '28d2eea9da801a4d84054e718110e53611df6bdcea8d62217103d85e711b76ed',
         'c54ce527c93261cdab6a03653d8cf8196d246147c8256b9995b7886c1dd22cfd'),
        ('lua/test/staged_ast_enrichment_contract_test.lua',
         '44dc32b99b50e051fb45fced11f3ede32afcc7d84a1124b90d10883485e03fee',
         'dd744cd5a34e0aef778258a4aa373e784f1a40fb6f83ae6ea9f1ee1fc2e0d2b4'),
        ('perl/LinkedSpec/StagedASTEnrichment.pm',
         '6a69d39e1d9de7b849ea429e532232d61f112755cf9b87ba2d16e1291e603f53',
         '24e54ff47b7704d914e7ade95292e3d0f7a4b0c647a771c77f5c6afab098621c'),
        ('rust/linkedspec-runtime/src/staged_ast_enrichment.rs',
         '123448aa6cd3c5c7d3802b2c4043dbc2fc217b43882087354dd10e189389e245',
         '8da40553120d0b02d55999d7eb23e7b2413d05c3d4a0344b761349dbf40cfbf1'),
        ('rust/linkedspec-runtime/tests/staged_ast_enrichment_contract.rs',
         '9bad6d2f0bbf43ade705b8d1bc2d2bead4058ef6d8222d2448dfd8e9289ace90',
         '5edb64813ad005ff7513c7420cd09121bd46c6c733c82731e4fccef2838114db'),
        ('t/staged_ast_enrichment_perl_contract.t',
         '1d86d958fbe159411b8e744522a58bebea66f299f253e2e013e989ba889360e5',
         '0d3889b281ed9e257ebf117d5aa2cb6e459bf3045dab504a5ed962629835f176'),
        ('tools/check_staged_ast_enrichment_contract.py',
         '0f0d0c2b80ae46a8b2cf48bf29359eb246c5010395a43ae2db4f0472764890b5',
         '52eaf322b63df6fe95fde6b636232854807443addbdb4a6807a50cd3c2ea967f'),
        ('tools/check_staged_ast_enrichment_six_runtime.sh',
         'cc1b2fb80ae1ebb4ffeab9af5de2432f55ad5c3a053d6b42ed6f1fef26fb7ca8',
         'a63eab61a617ccfeedb2da7b80fe00616e726dccdc7aff9d082eafa8a7555f78'),
        ('tools/run_lua_local.sh',
         '4713bb8ff741f4340c625f3fbc348f1449965b0dfac44d75e79379a95b4a9ae7',
         '824c3cf975f75ad6d257b3eac0066b223234ff684e6ba48db74282ea8cf5a8a1'),
    )
    transitions = (
        ('dart/lib/src/runtime/staged_ast_enrichment.dart', 'DART-STARTUP-READING.2.18.1',
         '659739a55c5e8db2295e138d5306244ed47016df', 'cc88321c85e358013515e3c7482f6c37628c056a',
         'd1c8de14ec76eacab1f237435e8f6e0c807e5849ed5a4dba10a79af0514d2f48',
         '22b071c437c23bc44663aaa507dd2d0c216d8aaf4c5da901c1c8de0b01c3dad9'),
        ('dart/lib/src/runtime/staged_ast_enrichment.dart', 'DART-STARTUP-READING.2.17.2',
         '56e4bb3b5e35f276a13b5df976d599273530365c', '993c28228e3d279f88286114815b638ba426f334',
         '22b071c437c23bc44663aaa507dd2d0c216d8aaf4c5da901c1c8de0b01c3dad9',
         '9f151b630a285f8ab66edf866c8c429b4048e7e5fcc9c0e5d640bb2eac975ab0'),
        ('perl/LinkedSpec/StagedASTEnrichment.pm', 'DART-STARTUP-READING.2.17.4',
         '993c28228e3d279f88286114815b638ba426f334', 'def980ac37a621c8c21560659a17c3b158b6b7aa',
         '6a69d39e1d9de7b849ea429e532232d61f112755cf9b87ba2d16e1291e603f53',
         '03ed0069143f246bde75f766a64fa67cade35f1646efff4df8a1897e1f3e1698'),
        ('rust/linkedspec-runtime/src/staged_ast_enrichment.rs', 'DART-STARTUP-READING.2.17.5',
         'def980ac37a621c8c21560659a17c3b158b6b7aa', '40cc6c4e174761404a0aaf58c96ae5ca24fe01da',
         '123448aa6cd3c5c7d3802b2c4043dbc2fc217b43882087354dd10e189389e245',
         '8da40553120d0b02d55999d7eb23e7b2413d05c3d4a0344b761349dbf40cfbf1'),
        ('julia/src/runtime/StagedAstEnrichment.jl', 'JULIA-STARTUP-READING.2.14.2',
         '40cc6c4e174761404a0aaf58c96ae5ca24fe01da', '76284d789b1eaa28d1322e041363b0825036ac21',
         '679b231e6db72135ac624cb4cc7aa3298d8b7dcccbe30399069178d68f8cecd3',
         'b88e926372623c62fe8c282f114cab3d1f60d5b1e810ea3cffbb2ec0a6c7f09a'),
        ('lua/src/linkedspec/staged_ast_enrichment.lua', 'LUA-STARTUP-READING.2.26.2',
         '76284d789b1eaa28d1322e041363b0825036ac21', 'b3dca2ae6eccc4eadb0fa4d7c155b50dcf3bc3a2',
         '28d2eea9da801a4d84054e718110e53611df6bdcea8d62217103d85e711b76ed',
         'c54ce527c93261cdab6a03653d8cf8196d246147c8256b9995b7886c1dd22cfd'),
        ('julia/src/runtime/StagedAstEnrichment.jl', 'JULIA-STARTUP-READING.2.13.1',
         '0464344d469b8441624773aa269a2af9e80ae765', '01ef62e3151c10be4325fda775c1e5e1549b7187',
         'b88e926372623c62fe8c282f114cab3d1f60d5b1e810ea3cffbb2ec0a6c7f09a',
         '9bc87519c530811e14618a2b5f38a2849a1a2399cfa93f17663a12690a1668c2'),
        ('perl/LinkedSpec/StagedASTEnrichment.pm', 'SESSION-STARTUP-READING.44.1',
         'f317a7f137f9239d64ff53a1da390bdc76f63233', '87c6c4619262de95a738ccde2fc0ce972a231ac6',
         '03ed0069143f246bde75f766a64fa67cade35f1646efff4df8a1897e1f3e1698',
         '24e54ff47b7704d914e7ade95292e3d0f7a4b0c647a771c77f5c6afab098621c'),
    )

    class DiagnosticSourceStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = tuple(row[0] for row in sources)
        SUPPORT = ('tools/check_staged_diagnostic_adoption_sources.py',)

        def report(self):
            return dict(super().report(), support=self.data['support'],
                committed_transitions=[
                    dict(path=name, owner=owner, activation_commit=parent,
                         source_commit=commit, before_sha256=before, current_sha256=after)
                    for name, owner, parent, commit, before, after in transitions],
                source_stage='hard-cap vocabulary, consumers, drivers and committed native repairs',
                scope='Exact source identities; all historical contract inputs and runtime observations retained; live hard-cap proof separate')

    data = dict(version=1, owner='DART-STARTUP-READING.2.17.3',
        activation_commit=PRODUCT_IMAGE_COMMIT,
        sources=[dict(path=name, before_sha256=before, current_sha256=after)
                 for name, before, after in sources],
        support=[dict(path='tools/check_staged_diagnostic_adoption_sources.py',
                      sha256='d626255c88cbaca8e66bf8915007c7946a46781c1661db327989906c26510eed')])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = DiagnosticSourceStage(raw, digest(raw), data['owner'], PRODUCT_IMAGE_COMMIT, git, read)
    previous = dict(stage.before)
    current_activation = '87c6c4619262de95a738ccde2fc0ce972a231ac6'
    changed = set()
    for name, _, parent, commit, before, after in transitions:
        require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                'diagnostic runtime successor parent mismatch')
        require(git('merge-base', commit, current_activation).strip() == commit.encode(),
                'diagnostic runtime successor is outside the activation ancestry')
        require(images.image(parent, name, before) == previous[name],
                'diagnostic runtime successor predecessor mismatch: ' + name)
        previous[name] = images.image(commit, name, after)
        changed.add(name)
    for name in changed:
        require(previous[name] == read(name), 'diagnostic runtime successor image mismatch: ' + name)
    return stage


def owned_lispish_strict_ci_stage(read=None):
    """Retain the runner and temporary owners before strict Lispish admission."""
    read = read_relative if read is None else read

    class LispishStrictCIStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = ('tools/run_ci_local.sh', PERL_STORAGE_MANIFEST)
        SUPPORT = ()

    owner = 'SEXPR-DOCUMENT-INTEGRATION.4'
    activation = '400a1f97ec8596ad7510535b56c266e835018a06'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[], sources=[
        dict(path='tools/run_ci_local.sh',
             before_sha256='ab8d689001b7c3768c3d68404ee83fc52c6ca79c4b6799d67cff8f8381a08f0a',
             current_sha256='b4de94a8b0f395ac0bd02b325ba24cbb000b801230ddc36b9b457ccb57e4772b'),
        dict(path=PERL_STORAGE_MANIFEST,
             before_sha256='f880551a5d22dc72cf08bcca71fab5bba743f1842a1950c74ca9fd43281d2a80',
             current_sha256='36a39b3ea5caf3668dcbbf3c642bfaffb2d3d1a505f74fea0855349ac28a9733'),
    ])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = LispishStrictCIStage(raw, digest(raw), owner, activation, git, read)
    _storage_manifest_inverse(read(PERL_STORAGE_MANIFEST), stage.before[PERL_STORAGE_MANIFEST],
                              ('t/lispish_strict_perl.t',), 'strict Lispish temporary owner addition')
    return stage


def owned_lua_classifier_migration_stage(read=None):
    """Preserve historical CI inputs beneath the Lua classifier migration."""
    read = owned_lispish_strict_ci_stage(read).read_before
    images = current_image_admissions(read)
    ignore = '.gitignore'
    ignore_before, ignore_after = lua_audit_images(
        ignore,
        'fd77ca473b22222c81ad157a6cca4dc080df166b051696b5ed5d01cc59457461',
        (('355436a9b6efdda7305db9f86e7db64e0ae297cc', 'd0ab746c73877e1a416f44e5e458da8bf0930e12',
          '59ec1b6b29e6d5f40745b5a0faf87e704c739e61ce2659bace9492d4a2e930fe'),
         ('d0ab746c73877e1a416f44e5e458da8bf0930e12', 'ba40fa8b576301dfbaa6c5dcf45664588011e187',
          '9491d4dd6d94cdf3c17d28fb7d514d811961a450fc75ba984b5f92da02988600'),
         ('ba40fa8b576301dfbaa6c5dcf45664588011e187', '4fb8f486965e3d136635b25ea2c1ee8659265ab0',
          '9f4cc634f92c7fda5dca46f4656d69801a03576f91060ec6221a9ee6558f6e02'),
         ('4fb8f486965e3d136635b25ea2c1ee8659265ab0', 'ec92239e4247029f3aed82178140b0577763c834',
          '7812f049431328b320163f8a7137f91fc928685854ae71433074094c797719f6'),
         ('ec92239e4247029f3aed82178140b0577763c834', '3c8690754564507147fa9c7cd9cd3169008a00b9',
          '6bb629d016c40f7879f9266a57eed7ede9ee74fb57247feb7aa009f1bc66f3d6'),
         ('3c8690754564507147fa9c7cd9cd3169008a00b9', 'fef1293a2e45d73a5ee579b7217378e7638c371c',
          '36bb4ec76a792a5f1c446b63abfe88724c46a4bbf8a93122301f569f16f76956')),
        images,
    )
    parser = 'lua/src/linkedspec/action_parser.lua'
    parser_before, parser_after = lua_audit_images(
        parser,
        'efb1f0afca5153d62aa7e5a8ef778f02e4e41482f02ca13a074e810efaa5e118',
        (('6db7bd9a7817657968c6345c576ee5a18cbcfa91', '5fd53ce31f26380b42169948073eb5e522a9d3c9',
          '47ce899208d868706af71cdfc4265f89203d9e6efe2564ec07f8b5cc0cab09fc'),
         (DIGIT_LABEL_CALL_PARENT, DIGIT_LABEL_CALL_COMMIT,
          '966035a4f8f78c7c19f95d1d0d8a65e3b44cf42782f9b7fb617d0abc153f2a29')),
        images,
    )
    require(read(ignore) == ignore_after, 'unreviewed artifact CI source: ' + ignore)
    require(read(parser) == parser_after, 'unreviewed artifact CI source: ' + parser)
    before_successors = {ignore: ignore_before, parser: parser_before}

    def read_at_classifier(path):
        return before_successors[path] if path in before_successors else read(path)

    sources = (
        ('.gitignore',
         '98e895f7d36047c2150deafb48e8c272ec5ee67874eac2b606cc26b667f557c6',
         'fd77ca473b22222c81ad157a6cca4dc080df166b051696b5ed5d01cc59457461'),
        ('lua/src/linkedspec/action_parser.lua',
         '74f4671960a2d3877509705b30d367bc607aed6390654228a58137a73abf3171',
         'efb1f0afca5153d62aa7e5a8ef778f02e4e41482f02ca13a074e810efaa5e118'),
        ('tools/check_staged_diagnostic_adoption_sources.py',
         'd626255c88cbaca8e66bf8915007c7946a46781c1661db327989906c26510eed',
         '81545f60c19232abca71a90db092c523c4c8c8c54b78421446aaf575ea171100'),
        ('tools/run_ci_local.sh',
         'b6a6a19be0a748963508f0b2dffdc38a783b9f5cb53f7ee46de660385756fcf9',
         'ab8d689001b7c3768c3d68404ee83fc52c6ca79c4b6799d67cff8f8381a08f0a'),
    )

    class LuaClassifierStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = tuple(row[0] for row in sources)
        SUPPORT = ()

    owner = 'LUA-STARTUP-READING.2.8.25'
    activation = '32e5a1095beaffdb803c27096aa210a7df0657c1'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[],
        sources=[dict(path=name, before_sha256=before, current_sha256=current)
                 for name, before, current in sources])
    raw = json.dumps(data, sort_keys=True).encode()
    return LuaClassifierStage(raw, digest(raw), owner, activation, git, read_at_classifier)


def owned_lua_diagnostic_consumer_stage(read=None):
    read = read_relative if read is None else read
    images = current_image_admissions(read)
    name = 'tools/check_staged_diagnostic_adoption_sources.py'
    read = perl_marker_dispatch_history(read, name)
    read = offline_carrier_history(read, name)
    activation = 'e8e70f99fcdb759cef028b35d6385410440390df'
    previous_commit = 'a68f8b141d4e808c2fc9431ae305b84ea0ccc7f7'
    previous_sha256 = '3c48e391077f012c77df34fed087f93c35cb600a6019f7950f55940180aecf26'
    require(git('rev-parse', previous_commit + '^1').strip() == activation.encode(),
            'Lua diagnostic consumer predecessor mismatch')
    images.image(previous_commit, name, previous_sha256)

    class LuaDiagnosticConsumerStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = (name,)
        SUPPORT = ()

        def report(self):
            return dict(super().report(), previous_commit=previous_commit,
                        previous_sha256=previous_sha256)

    owner = 'SESSION-STARTUP-READING.58.3'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[], sources=[dict(
        path=name,
        before_sha256='81545f60c19232abca71a90db092c523c4c8c8c54b78421446aaf575ea171100',
        current_sha256='8f8beb7e81ae50f8e939d9f48e3d1f33559b1544d95e7a82cd92bcc0d7b24b18')])
    raw = json.dumps(data, sort_keys=True).encode()
    return LuaDiagnosticConsumerStage(raw, digest(raw), owner, activation, git, read)


def owned_bare_edge_artifact_stage(read=None):
    """Admit the source-link check and test before exposing the earlier guard."""
    read = read_relative if read is None else read
    images = current_image_admissions(read)
    owner = 'SESSION-STARTUP-READING.57.6.2'
    parent = '0f77d0dc1ed8fb72cd5462b7709593f9fa8af61d'
    commit = '7186055aa77af3dd78ef0b014495b75755738d25'
    sources = (
        ('tools/check_generated_artifacts.py',
         'e2e39998bf62c865986d46fc8162682845e736e400da2b79ca32b265a1971123',
         '56ffe4ced266e6cefe7eea4dc2de9861d9940588279a56c958ca082b97a7aad2'),
        ('tools/test_generated_artifacts.py',
         'aff00f6afc9f89f1c93281eec92fc1f2796cd1881481ab6287af9abd885004b9',
         '50cf9c0dd7e702a241696098b33bd10fb249ea33edb37cb05c3b620d937bc602'),
    )

    class BareEdgeArtifactStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = tuple(row[0] for row in sources)
        SUPPORT = ()

    require(git('rev-parse', commit + '^1').strip() == parent.encode(),
            'bare-edge artifact parent mismatch')
    data = dict(version=1, owner=owner, activation_commit=parent, support=[],
        sources=[dict(path=name, before_sha256=before, current_sha256=after)
                 for name, before, after in sources])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = BareEdgeArtifactStage(raw, digest(raw), owner, parent, git, read)
    for name, _, after in sources:
        require(images.image(commit, name, after) == read(name),
                'bare-edge artifact successor mismatch: ' + name)
    return stage


def owned_unbounded_task_store_stage(read=None):
    """Admit per-part task limits and retain the prior gate sources."""
    read = read_relative if read is None else read
    current_image_admissions(read)
    sources = (
        ('doctrine/readme_stability/routes.jsonl',
         'a66f65b1d7456e56d77746e5524ddccdf6dda700dd0bfd9b39815e26d66ad904',
         'a96040576e90daf075923f14616f43ad08c93df41c0a0dda192fd3ddd22b3554'),
        ('scripts/check_startup_task_partitions.pl',
         'f80068b18497d057e43d9a9df83b021adf62508eba40e7a3ff77bbb8161411ec',
         'f39ad299c1ed797cd4e290b3fbf9bef3cc797b1a47eca807a33483197387cd80'),
        ('scripts/check_task_tree_partitions.pl',
         '41802df07ab96313bac183bb288f643ae0dc50344c3fe9af2a9212eaeff25fa8',
         '572598e57f4c32ea4448fd6ea87c1e6d270f23faed6524bc364dbea76f134eec'),
        ('tools/test_task_tree_index.py',
         'a6eb456292488c4bd7c25aa2c043b13bcd1d6b15e8f094d2e5edc36fdb09728e',
         'e6f204ce91e06dae9f442b8723fd570c6d305c206b8ba387b9a526a64b2c2343'),
    )

    class TaskStoreStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = tuple(row[0] for row in sources)
        SUPPORT = ()

    owner = 'LIVE-DOCUMENT-PRESSURE-CONTAINMENT.18'
    activation = '6900504ff3b26c0baccdc0e22300f061bb30c071'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[],
                sources=[dict(path=name, before_sha256=before, current_sha256=current)
                         for name, before, current in sources])
    raw = json.dumps(data, sort_keys=True).encode()
    return TaskStoreStage(raw, digest(raw), owner, activation, git, read)


def owned_mdbook_reference_scope_stage(read):
    """Restore the prior routing and scope sources for historical objectives."""
    current_image_admissions(read)
    sources = (
        ('doctrine/readme_stability/routes.jsonl',
         'd1decfe5fa87b60b068daedad7484d863fad3835053c7bae693109df90488d9c',
         'a66f65b1d7456e56d77746e5524ddccdf6dda700dd0bfd9b39815e26d66ad904'),
        ('tools/reference_scope.py',
         '5112e47a3e96e51267434daa21377d369f20503f4c785f896cf7f02906bcd8a0',
         '75c2a5d31ce4a3898ac0303463efd66b576064e83a9dcb22fb9083db90d621f9'),
    )

    class MdBookReferenceStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = tuple(row[0] for row in sources)
        SUPPORT = ()

    owner = 'LIVE-DOCUMENT-PRESSURE-CONTAINMENT.17'
    activation = 'ce6c65b3aebd69814f0633e5b1adb15371e78f9d'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[],
                sources=[dict(path=name, before_sha256=before, current_sha256=current)
                         for name, before, current in sources])
    raw = json.dumps(data, sort_keys=True).encode()
    return MdBookReferenceStage(raw, digest(raw), owner, activation, git, read)


def owned_hosted_ci_doctrine_stage(read=None):
    """Preserve the doctrine driver used by the earlier CI support tables."""
    read = read_relative if read is None else read
    current_image_admissions(read)
    name = 'scripts/check_doctrines.sh'

    class HostedCIDoctrineStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = (name,)
        SUPPORT = ()

    owner = 'HOSTED-CI.1'
    activation = '7abcb59f9e175f9a78c6ddaf2d8dc5b427f340f4'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[], sources=[dict(
        path=name,
        before_sha256='19d74421986e49df14abf09cd21275a749950baf8bcb9b163be01676e20bae65',
        current_sha256='36eb5a51ea17aca53f8f9952b790b726b00078640402d20c27ca49714ca13785')])
    raw = json.dumps(data, sort_keys=True).encode()
    return HostedCIDoctrineStage(raw, digest(raw), owner, activation, git, read)


def owned_hosted_task_index_stage(read=None):
    """Restore the task-index fixture before its clean-checkout repair."""
    read = read_relative if read is None else read
    current_image_admissions(read)
    name = 'tools/test_task_tree_index.py'

    class HostedTaskIndexStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = (name,)
        SUPPORT = ()

    owner = 'HOSTED-CI.2.2.1'
    activation = 'cd28087bd78d0eb7442547f9a575d249e2deb649'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[], sources=[dict(
        path=name,
        before_sha256='e6f204ce91e06dae9f442b8723fd570c6d305c206b8ba387b9a526a64b2c2343',
        current_sha256='aa93537718dac02f0dc5bd55321de6638377e1afb06d6698bc4e56bc211edbb4')])
    raw = json.dumps(data, sort_keys=True).encode()
    return HostedTaskIndexStage(raw, digest(raw), owner, activation, git, read)


def owned_hosted_task_narrative_stage(read=None):
    """Restore the task-narrative fixture before its managed scratch repair."""
    read = read_relative if read is None else read
    current_image_admissions(read)
    name = 'tools/test_task_narrative.py'

    class HostedTaskNarrativeStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = (name,)
        SUPPORT = ()

    owner = 'HOSTED-CI.2.2.3'
    activation = '5f37d0821cfdc359eb2696c4cf93e08220faa9cb'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[], sources=[dict(
        path=name,
        before_sha256='4104b965f2c155ec637b89e492988c8b327e04f81956b9afffcb2e3e31128cb3',
        current_sha256='9d8f9273980b1de4c5736d012a67c321bfc93db10be6f154265d8baa7dfa1f4b')])
    raw = json.dumps(data, sort_keys=True).encode()
    return HostedTaskNarrativeStage(raw, digest(raw), owner, activation, git, read)


def owned_perl_root_entry_fixture_stage(read=None):
    """Retain the generated-source fixture before the root entry-span update."""
    read = read_relative if read is None else read
    name = 't/generated_source_contract.t'

    class PerlRootEntryFixtureStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = (name,)
        SUPPORT = ()

    owner = 'SESSION-STARTUP-READING.14.10'
    activation = '259b61521675c77187353511ecd76dd13bad3060'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[], sources=[dict(
        path=name,
        before_sha256='bfd0f3850de17fc7c3137bf46c90546c571abb714b96bafab76416b964b23da9',
        current_sha256='45d6e0dbc07807ee92b19a8d3b4a20a5bc7b2b96fec92ad896405052773217de')])
    raw = json.dumps(data, sort_keys=True).encode()
    return PerlRootEntryFixtureStage(raw, digest(raw), owner, activation, git, read)


def owned_perl_string_fixture_stage(read=None):
    """Retain the generated-source fixture before the string-value regression."""
    read = owned_perl_root_entry_fixture_stage(read).read_before
    current_image_admissions(read)
    name = 't/generated_source_contract.t'

    class PerlStringFixtureStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = (name,)
        SUPPORT = ()

    owner = 'SUPPORTING-SOURCE-READING.2.4'
    activation = '845ff51da8cfe30e4d546abd64d81197f3aa3c78'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[], sources=[dict(
        path=name,
        before_sha256='9c16c786c37ea96cb74f82c6e6b95d05fb083f04990c1139732f9082866c545e',
        current_sha256='bfd0f3850de17fc7c3137bf46c90546c571abb714b96bafab76416b964b23da9')])
    raw = json.dumps(data, sort_keys=True).encode()
    return PerlStringFixtureStage(raw, digest(raw), owner, activation, git, read)


def owned_perl_gap_directive_fixture_stage(read=None):
    """Keep the original gap-capture fixture available to historical audits."""
    read = read_relative if read is None else read
    current_image_admissions(read)
    name = 't/inter_match_gap_capture_perl_contract.t'

    class PerlGapDirectiveFixtureStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = (name,)
        SUPPORT = ()

    owner = 'SUPPORTING-SOURCE-READING.2.19'
    activation = 'b821596e539cf9519a9469963113c314050ac3a0'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[], sources=[dict(
        path=name,
        before_sha256='4604ccc0cf68949146a3778ea5627d4a470fdb3925f4b5f1114a2cbe5eb90e52',
        current_sha256='f771bd5266d2a82013781c2016d625e55c2358face764913b8c8e5da4018dcdc')])
    raw = json.dumps(data, sort_keys=True).encode()
    return PerlGapDirectiveFixtureStage(raw, digest(raw), owner, activation, git, read)


def owned_reference_scope_migration_stage(read=None):
    """Expose the exact predecessor of the reference-scope source migration."""
    gap_directive_fixture = owned_perl_gap_directive_fixture_stage(read)
    string_fixture = owned_perl_string_fixture_stage(gap_directive_fixture.read_before)
    task_narrative = owned_hosted_task_narrative_stage(string_fixture.read_before)
    task_index = owned_hosted_task_index_stage(task_narrative.read_before)
    hosted = owned_hosted_ci_doctrine_stage(task_index.read_before)
    task_store = owned_unbounded_task_store_stage(hosted.read_before)
    mdbook = owned_mdbook_reference_scope_stage(task_store.read_before)
    artifacts = owned_bare_edge_artifact_stage(mdbook.read_before)
    diagnostic_consumer = owned_lua_diagnostic_consumer_stage(artifacts.read_before)
    read = owned_lua_classifier_migration_stage(diagnostic_consumer.read_before).read_before
    current_image_admissions(read)
    images = (
        ('doctrine/project_data_storage/python_temporary_owners.json',
         '08fa3964e9cdd9218affa3c8d08596433afaab83fab7d5d04fd21b4e621a8e0c',
         '247988ac605a52a408164bdc959954a730942075371138567697c46e2b02ced5'),
        ('tools/reference_scope.py',
         'c75fa3076ed91594288c6f0c1ad6a4655e7abab5ce91591242f30d9be597a3cd',
         '5112e47a3e96e51267434daa21377d369f20503f4c785f896cf7f02906bcd8a0'),
        ('tools/test_generated_artifacts.py',
         'b29389a0d9523b88cb749668e56986e7a37a2d8e386a36eb8d67f87a4e9ff976',
         'aff00f6afc9f89f1c93281eec92fc1f2796cd1881481ab6287af9abd885004b9'),
        ('.gitignore',
         '771c854482c60b4674e95fefcf09900672d8064d62bc9fbfbe59be527396ed67',
         '98e895f7d36047c2150deafb48e8c272ec5ee67874eac2b606cc26b667f557c6'),
    )

    class ReferenceScopeStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = tuple(row[0] for row in images)
        SUPPORT = ()

    owner = 'JULIA-STARTUP-READING.2.29'
    activation = 'cee27d9f7bb2ada7c1b015436a9fc10f928cb0e1'
    data = dict(version=1, owner=owner, activation_commit=activation,
        sources=[dict(path=name, before_sha256=before, current_sha256=current)
                 for name, before, current in images], support=[])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = ReferenceScopeStage(raw, digest(raw), owner, activation, git, read)
    inventory = images[0][0]
    _storage_manifest_inverse(stage.before[inventory], read(inventory),
                              ('tools/update_reference_scope.py',),
                              'reference scope temporary owner removal')
    return stage


def owned_factory_source_stage(read=None):
    """Retain the artifact guard source required by earlier CI support checks."""
    scope = owned_reference_scope_migration_stage(read)
    perl_predecessor = perl_entry_compiler_predecessor(scope.read_before)
    lua_predecessor = lua_audit_predecessor(perl_predecessor)
    action_predecessor = julia_action_parser_predecessor(lua_predecessor)
    factory_input = named_selector_predecessor(action_predecessor)
    stage = factory_source_predecessor_stage(factory_input)
    stage.reference_scope_migration = scope
    stage.factory_input = factory_input
    return stage


def perl_entry_compiler_predecessor(read):
    """Preserve the compiler image before LUA-STARTUP-READING.2.19.4.1."""
    name = 'perl/LinkedSpec/Compiler.pm'
    parent = '9387387d4acb80f2caaaa7059151beca2b96d929'
    commit = '487f2c8681519b767743070c3455a1647917087d'
    require(git('rev-parse', commit + '^1').strip() == parent.encode(),
            'Perl entry compiler successor parent mismatch')
    images = current_image_admissions(read)
    before = images.image(parent, name, '465711aa108aba5be83f5d83571e5d5ed7c1d7ce5186a769865a45b18f6715b3')
    after = images.image(commit, name, '6e5c5307b9e5695873ce0389671661f3fdcc237b119275929d38f53e993e31ba')
    transitions = (
        ('b75a9f3a51b13f11a8edb165ce4a7ccf977a5a93', '5d61bc44bcc4ad2788220d7aa5ac6c4b9c59d443',
         '80810e9b330b35204d995b3ed145ac8cddbf27e19cca249f326ea20e3fc78008'),
        ('abf5d76f75bfa927ccd53f83d0e317ca4483ae36', '2d078c22019b2f5e2abb78b144303f90dd066293',
         'a799434e3360c5f1bf9321961344e0b84f48187537ed88b27a814451865ef8d9'),
        ('fa9fbbf749ede63c8c7c0833f1482b4dab01f6b2', '850af7907dc117dde4c45a8d2e89041ffe633dc2',
         'e3921b0abc850d2a53996b775a08dd45a2f7ffe681a919b3567e30a0da67d05b'),
        ('faf90c6c7fe70a4ff8aa006938491fe0d82135ea', 'c708438c9736312f196a58b4c1cc890b491e5e27',
         '9f2ef2180537e44afaa2d1da1464c7928a5f53d3b4e717567d775e6f3cb2e35c'),
        ('b35a7f8c4abeebd8e8531c97d209b91667d3e413', 'e24def1b4ee0f4473548fdd1dbd7350029ff3528',
         'a19dcfe1c421c20c39692e50964c472355520eae14ba50e3c0ad6bffbff5447e'),
        # Standalone UTF-8 output and exact structural rule labels.
        ('1813b5f38f4268bc54c9d4396378709098ea7296', 'e8a9bb24045f5694fd88744cac6ae92f7df69cc3',
         '5dfa0df7b0301498e20ff9b16598fbd6cc8cfd0b5d4b9df6a1385fcd27dee7cf'),
        ('e8a9bb24045f5694fd88744cac6ae92f7df69cc3', 'd66307d875b8b07aac4590718fd899d5449078bd',
         'dc0fd79576464a9fea386965c433c9acbe8c3ca2eb6227e83db758dc7c4ffa79'),
    )
    for predecessor, successor, fingerprint in transitions:
        require(git('rev-parse', successor + '^1').strip() == predecessor.encode(),
                'Perl entry compiler successor parent mismatch')
        require(images.image(predecessor, name, digest(after)) == after,
                'Perl entry compiler successor preimage mismatch')
        after = images.image(successor, name, fingerprint)
    require(read(name) == after, 'unreviewed Perl entry compiler successor: ' + name)
    return lambda path: before if path == name else read(path)


LUA_STORAGE_AUDIT_SOURCE = 'tools/test_lua_project_data_storage.sh'
LUA_SOURCE_EMITTER = 'lua/src/linkedspec/source_emitter.lua'
LUA_AUDIT_CURRENT_SHA256 = {
    # LUA-STARTUP-READING.2.27.2 preserves JSON null during marker detachment.
    'lua/src/linkedspec/staged_ast_enrichment.lua':
        'ddf31d6fe7dac405eec93a9557b9015f7a921704a0421395ba0a7fccb2ee94c8',
}
LUA_AUDIT_TRANSITIONS = (
    ('lua/src/linkedspec/action_parser.lua',
     '055835b9c7eefb1ba2773e4c7b3870c2130221358ba856b280184238882819fc', (
        ('7e6d0a859f4f64164df532966becd1b0b75d0fd4', '870b5ac348b9a243030248c139cf12c318670c63',
         '97d9998fbcc42496bb2f5cd2374c79a3ceb63ba870e0e169e7cca488c345bea5'),
        ('943a07ebe0dad2829bebaa5262d467755dc28860', 'bfa9e1280ad9931ebc8ba16edd1735ea43d6d181',
         'e8e3b6198771c60f2571967998fa9a085e28bacaff2661c91d86fa773869887d'),
        ('9d1935782f1094cf9efb57f8ae6e8c5fc8e7577c', '2614029b94aa487bb2ab5d88d9457f9a1c5e5f68',
         '8cb45380898e1ed50876daf14c44ad3c81553a46091da4e7c044521b436458df'),
        ('3c2399293c542c52c321a2af5b4ae106bc03a4ea', '2c74207858f7e80e14cfb0416435a2edef748ebe',
         '054155fbbd323d34df5e1469dc3921f9de56aae49f899ec2ff8e60bdcc3b163f'),
        ('2c74207858f7e80e14cfb0416435a2edef748ebe', '1bd00a100734cbb14de658f46faeaed09673112e',
         '74f4671960a2d3877509705b30d367bc607aed6390654228a58137a73abf3171'),
    )),
    ('lua/src/linkedspec/action_contracts.lua',
     'b4187bb6d1381a25789afc6e4b6642137cd1e5d05d3838d7882e28cc4d0b9c66', (
        ('1bd00a100734cbb14de658f46faeaed09673112e', 'f6b86aa1cac7f021d4df8f80d562c2c65dc14c9f',
         '25b4f8f95b8cbb0e56d7d7597e6f0c7909440c89fe5adabc634fcb3e5905efac'),
    )),
    ('lua/src/linkedspec/interpreter.lua',
     'ecd3ef1ee80120d06aab980ef8cbca44bb6d57972f945b3263ab09392dc51098', (
        ('f6b86aa1cac7f021d4df8f80d562c2c65dc14c9f', 'bd6438db24ce8c4780f654d6a2bfb95fd409efbd',
         '8759bb7b77a47ef606f5f94c44bc627436149b4841d89fa3c655e795a48ffb41'),
        ('bd6438db24ce8c4780f654d6a2bfb95fd409efbd', '51da43ac9be34c70d5d7026a3a9101d3c4a57c76',
         '0b45548d1b51e8112f1bf266456fcc94fd90c62ea5df5918588cfa0022c75a61'),
        ('27dcfec2855994cf79c3d48580ab92357227488f', '4f309638d21e399669778e82b96013a3ced9cc92',
         '2e93c086b91a223abbf4096da035009bc8958023d599c396ce684baa58d10598'),
        ('ab42666177628fcdafb43460e331d99c9ce9caa1', '00cac4c3b0caaa97a0e537682b67df66a2a7eabf',
         '5286a81c546f7de632a2a10fbc2b91d17f57180526a4819c09717de5dd45d37c'),
        ('fab26a3981befe0353216f0cf14b75b30d7f85df', '033def7454d03f18f71dab411e265ee1069edba0',
         '4d6219b88f9a12006e1ad9b57138e4e6786d41797703ad9618825d4e2978d527'),
        ('033def7454d03f18f71dab411e265ee1069edba0', 'e040ce4dff070687c806296269f29327c0c7f91b',
         'cfde5b4a66cdde0769a6b9d20478561280ae2d192dddb2389975abe77f1a2691'),
        ('42f638cdb1292f6970cb3a872607e4a4b452d939', '4d42063a8923b0b6b89169be1cef9943b6561f9a',
         'f825e62362f25ac927390ed1647a9f510bf837617d798295f687ee27c86ed614'),
        ('7b716959809b3f6a3c90a49fe1a252bde6b70c04', '16d0a894c06c7678696ac0fc22caf6505aae4b34',
         '6c52fc921f6a8c93343e739b8e41e6099e63f1e93fccf522cb5bd7bbd4736e04'),
        ('14f1a9de7a42fc8b3f0eb82257febe1e8d48b9dc', 'e9fadb8db2c62230fc779a70c7c87d1b0a32f88a',
         '94f3aff380bcbb3e5ebca22c732a3a0185bed55855ab7328622fd3409c6e79a7'),
        ('9d6a307a49a63c6040358cb2c5ec638453974b39', 'd7d68b9889af382077969bc826dabe7d23920713',
         '294c1ac7c6a75247201c7a4f07e02d76f341048f588e5049e7d4e8b18ccc80df'),
        ('edb1b22b3bfc052a67b582fe89a60406ca2befe2', '12bf5a63dd4884c06a2bbed0a8b7bc93efcaf944',
         'c0ad57996745b57c5ca20bced51a8d8d5262b99d9ea6c4082385d26d7c79f97c'),
        ('d87bc450d5228c55144c22b279fcb97f68902225', '10ac6205037bea4f561d9888201381174f9b76c2',
         'f585e0ed072cdb5e4f38bea9f4ce705adf025b9d4a7b3768261d789a5e9a82dd'),
        ('c4ce3a60bc7fadc3c0e9bafb018b47a43dca6cfc', '330e0dd70198d7189e3630bacaacbfb10d375f65',
         'bb7b54ce8d422e49b9b924e5d5e541462ff06ac86630119b90d7bc7fe2c03fc9'),
        ('ae6a8bc6380252b72731afe9d48d6e2ff7b77860', 'b35a7f8c4abeebd8e8531c97d209b91667d3e413',
         '0c5295a9675cf81886b4d1fd64f6e8755943f4f9d4d245fc6a31e5ba42329f56'),
        ('e24def1b4ee0f4473548fdd1dbd7350029ff3528', '7a2492dc74402dc96418348e102e9f124d033ce2',
         '7961bee62fa5e342477d1ce81909cb7cd43f26a029108f1fd13fe47bb2bcb59c'),
        ('cafe605ffd0d876ba66d413fc663f5192c52b7f8', '791a1f093a5bbdaf5050b1fe8243543222492ef7',
         '2bf67d82605dbdf54cedeb59def56f816df6f0b76a1f4238feff7184c9f1aa27'),
        ('c2b07c41d08dc449c3e96ae3261e2d579f8148fe', '22acd0418ffd49e05be48c5f949fed2e0f49a981',
         '5d076ec33706939de22b91c8331a4fa48fa9aca9540c9c1e72ec58e2d59d7182'),
        ('c3d511aa99da48f925ead41fef5225eb93320ed9', 'b8c281d6412d56b0c5c981987f223c432a07ae0f',
         '536a25f708ecaa34dbddc9f1888b11916022c2267ab761b739bd3c4ac51587e5'),
    )),
    ('lua/src/linkedspec/compiled_spec.lua',
     '9615ba900b620694926d24cccd8f4f2c08853fb498968dd5458bd14e33079ff8', (
        ('ab42666177628fcdafb43460e331d99c9ce9caa1', '00cac4c3b0caaa97a0e537682b67df66a2a7eabf',
         '8c9e8666e000e836882a3d97c461996d39aa425dd319df90f238ce6eadad0577'),
    )),
    (LUA_SOURCE_EMITTER,
     'b20dde552b13c5cb3ae3b118dc11df72849628aa61a92db986da4d7cefd0c79a', (
        ('7c626f505d7f9b8a46255f3fd0b96d9ab3aac638', 'cf9dfea61f7cab5f3417c613b351523c5019c13b',
         '20062b8c70c96d5ce40753a9fac74000125a82157fda5a1a4d1a54a379492fc0'),
        ('f922353deb12e3098d4252ca0b8f6fd9ac653245', '767edece595dace0e6a2b671caab5393f6cb328c',
         '1ad0cd668acdd2ad88edb6ac374bf5fcd9a9280a5f636c2a9536e113ca18d76b'),
        ('767edece595dace0e6a2b671caab5393f6cb328c', '15c1946766ea439252fbfd61c80b9ed25dae8bd3',
         'b19aa15611c590829bca59bffaae7da984b2ef19110c1ce1fa9146c9336512f6'),
        ('e7eb81e9377a5cfc7a0ea571bbb57c6d1f97c62f', '59dac4693236004a28b8488cae0906105fa20c22',
         '6a69c2665dd554f3d3fade457ec70540b937f93714b331939d50307f8b094147'),
    )),
    ('lua/src/linkedspec/staged_ast_enrichment.lua',
     'c54ce527c93261cdab6a03653d8cf8196d246147c8256b9995b7886c1dd22cfd', (
        ('a915b250f213b79265aefb45857ce9de475c0733', '45e397d25fe13f3cf836a47e9ad79867cdb5e959',
         'd8777d0663cfd1a36548d5ea416f3fd94ca60bb9e096b09a4a0f7ad6e1b5416d'),
        ('a7d403e3d499fa2f4008b9e0adbb8bf2d70266b4', '33557dfd84c78dda91c0629b70d857c5f85f28ee',
         '18cb137965639f2b003857ecb60dd1e21414fbfcff02f1c480de5886b5c0c211'),
        ('33557dfd84c78dda91c0629b70d857c5f85f28ee', 'cf6be0783646d261154007cc896989d4f7f25051',
         '94bb3e41d79107dd5770f1460a10bd4ca0dbb9bf08bcaf91ff637b9938304a9f'),
    )),
    ('lua/test/inter_match_gap_capture_contract_test.lua',
     '323a3fca5c7d3e1a85af8f387b0efec3bff779feb5478974d195a5da930f05ce', (
        ('74919a43009fbc99098606bed23690db5e71d9d8', '453fbed16fc6d74442c2d290aba0d170fc1e0f04',
         '30c5556220ef594dc0a3bb972f4cfbe0ed09a1015e618a135953a1b23eec3e51'),
        ('d87bc450d5228c55144c22b279fcb97f68902225', '10ac6205037bea4f561d9888201381174f9b76c2',
         'e05a8a693415ad7d74cd18c79b48d2aaa3ed99f47aba415ca9a0a60cbc5d7ef4'),
    )),
    ('lua/test/staged_ast_enrichment_contract_test.lua',
     'dd744cd5a34e0aef778258a4aa373e784f1a40fb6f83ae6ea9f1ee1fc2e0d2b4', (
        ('a915b250f213b79265aefb45857ce9de475c0733', '45e397d25fe13f3cf836a47e9ad79867cdb5e959',
         '34a1c2342c7acfe0608a2eb471e25195333fb74531a4928dc55970ad96f072e2'),
        ('292ff31a087a23fa74848f55d6fd8fb5ead27016', 'af321a99b17daae164bcad4a36869613006c3d04',
         'aedc50376fa3e88edee9bb0b4f156f7c59c66d65be5b6a2a7127c244f6d16699'),
        ('af321a99b17daae164bcad4a36869613006c3d04', '22834cab8bc429925c2b8960e0829045b1a0e72f',
         'b0c0a238c40c77f1a54af55dea74234fd2e11a2b297ca8bc11eb700da780e5fd'),
        ('1e96b7ce48f0160c1cb64db1eb656432fe34c223', 'a0074142723f0b64af65140ac4b889b746b9979a',
         '32e468d53066cfc57259f107dec96bc876bb6cd846a347104a02d83b541fc4b7'),
        ('fab26a3981befe0353216f0cf14b75b30d7f85df', '033def7454d03f18f71dab411e265ee1069edba0',
         'd5087f2d134fa2e335d904684eb351e6cd80fb448f79d3903b433faf9968f72d'),
    )),
)


def lua_audit_images(name, before, transitions, images):
    original = images.image(transitions[0][0], name, before)
    current = original
    for parent, commit, fingerprint in transitions:
        require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                'Lua successor parent mismatch: ' + name)
        require(images.image(parent, name, digest(current)) == current,
                'Lua successor preimage mismatch: ' + name)
        successor = images.image(commit, name, fingerprint)
        require(successor != current, 'redundant Lua successor: ' + name)
        current = successor
    return original, current


def lua_audit_predecessor(read):
    """Keep the Lua audit inputs at their previously admitted source views."""
    images = current_image_admissions(read)
    predecessors = {}
    for name, before, transitions in LUA_AUDIT_TRANSITIONS:
        predecessors[name], current = lua_audit_images(name, before, transitions, images)
        expected = LUA_AUDIT_CURRENT_SHA256.get(name, digest(current))
        require(digest(read(name)) == expected, 'unreviewed Lua successor: ' + name)

    class LuaStorageStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = (LUA_STORAGE_AUDIT_SOURCE,)
        SUPPORT = ()

    owner = 'LUA-STARTUP-READING.2.2.1'
    activation = '812fe063ae64c1141a776ec28e01b9d9bdb15962'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[], sources=[dict(
        path=LUA_STORAGE_AUDIT_SOURCE,
        before_sha256='8e5fbcae1498a5bb864907e5a6c9d55fab8f2b760bf334fbdc96ff0a839d48d8',
        current_sha256='781617c67f9dc623d71297299fc7a5bccc0e10f8cead42734c515eabdee8c0f8')])
    raw = json.dumps(data, sort_keys=True).encode()
    storage = LuaStorageStage(raw, digest(raw), owner, activation, git, read)
    return lambda name: predecessors[name] if name in predecessors else storage.read_before(name)


def falsify_lua_audit_predecessor():
    read = owned_reference_scope_migration_stage().read_before
    rejected = []
    targets = [(name, 'unreviewed Lua successor: ') for name, _, _ in LUA_AUDIT_TRANSITIONS]
    targets.append((LUA_STORAGE_AUDIT_SOURCE, 'unreviewed artifact CI source: '))
    for target, message in targets:
        def corrupted(name):
            raw = read(name)
            return raw + b' ' if name == target else raw
        try:
            lua_audit_predecessor(corrupted)
        except ValueError as error:
            require(str(error) == message + target, 'unrelated Lua audit input rejection')
            rejected.append(target)
        else:
            raise ValueError('Lua audit input corruption admitted: ' + target)
    return rejected


def julia_action_parser_predecessor(read):
    """Verify the committed Julia lexical repairs and expose the earlier image."""
    images = current_image_admissions(read)
    path = 'julia/src/action/ActionParser.jl'
    expected = next(row['current_sha256'] for row in images.report() if row['path'] == path)
    transitions = (
        ('f1d5dadc9a776d9eb4419988cfdd1790ad99cc14', 'afa6fbc5de0e052ddd72f3d3901bdceac2b9f164',
         '7ed6a934611b81b64ccf1d40c90a1a8b20c17a5c001acafc2483a2e48d8ab39a'),
        ('afa6fbc5de0e052ddd72f3d3901bdceac2b9f164', '3da1e2aabf759adc500996a8628668c91ea726f8',
         'e4528ad4292e6e79860e763184f5807e75c6b6ece61e3da2eb22ec3ee8868c5a'),
        ('3da1e2aabf759adc500996a8628668c91ea726f8', '887051d542410580ac2efb02bbdbacc74d1dee34',
         'c692a63201718acdf38bfdfb8b5b3073dbc0ff4135c62d10eedc0ff5ecbd32c9'),
        ('972250074775ab5dad2a8f4fa625e5a3e9489733', '906732a30f14bc29483dc744f5271e6a027a9d7c',
         'eda6845ef311100c2bee3956f1e2bd16aedb7c759204da389c938e0e60cf65b0'),
        ('01ef62e3151c10be4325fda775c1e5e1549b7187', 'cd079f3d9e4f21f72fd577e247ba8301b2ac65ae',
         '5624a0aaa01a1a5af75832ff993d14a6ee83df0fc6a4bbca5e1488d1a06f0945'),
        ('05127590ee4c7ec2cc8858f81b83fa66ad0b6cb4', 'e963c389d3801cd74ba7b023eace833fede17e75',
         '48acb7dd306636596233c0835485a7f533c87ddf9f950922763c96b3c8b31ceb'),
        ('97f5808f370ee380316f896615d8e6f838bb8be8', '6db7bd9a7817657968c6345c576ee5a18cbcfa91',
         '2a768a858752920a8307b84c3b425024e112b66cac2ab9ebbe895bbd1794c1cd'),
        ('1a58c6b21a1d432e265a26c6f08e8760dea0f976', 'b9eda7d108a9ff211c40371aa6ebd313041843bd',
         'b0478777a020408b8ce38b3d4f0ff915c6257ac9f24c88d375b10302d34e6cba'),
        (DIGIT_LABEL_CALL_PARENT, DIGIT_LABEL_CALL_COMMIT,
         'e07ee5083b3fa09057b88614bdbc0e3aefedd7fd18c895be6249f38c783b9516'),
    )
    original = images.image(transitions[0][0], path, expected)
    current = original
    for parent, commit, fingerprint in transitions:
        require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                'Julia action parser successor parent mismatch')
        require(images.image(parent, path, digest(current)) == current,
                'Julia action parser successor preimage mismatch')
        successor = images.image(commit, path, fingerprint)
        require(successor != current, 'redundant Julia action parser successor')
        current = successor
    require(read(path) == current, 'unreviewed Julia action parser successor: ' + path)
    return lambda name: original if name == path else read(name)


def named_selector_predecessor(read):
    """Verify committed selector fixes and expose the prior compiler images."""
    images = current_image_admissions(read)
    expected = {row['path']: row['current_sha256'] for row in images.report()}
    transitions = (
        ('dart/lib/src/compiler/compiled_spec.dart', (
            ('0e87d8c0e47bb93c3765323dd5033da23aaa8ce5', '6ee2dc735c83bf69f4b388c0d65f80463ab1b8ff',
             '3cb7ecb2898e8a9d1cd5feff05ba588d03c078f1f008952f37a125f88b714264'),
            ('04ec30c60f8df16bb9680348879e6e8cd575facd', '9f88514278872196677027a96f9a6b86a8a7a631',
             'f38d31974cae6892aac40750b759958af9a540faf13c5096f0ed2d407b25c3e6'),
        )),
        ('julia/src/compiler/CompiledSpec.jl', (
            ('6ee2dc735c83bf69f4b388c0d65f80463ab1b8ff', '8033691ac16eb44a9f05a72e00e0855108c75011',
             '138bffa238980dacf656ba4cddb07f231fad6b70be78907ee13e5d396a1c704b'),
            ('9f7fec59e594305e29d0e5f03aa5d2884393bc3a', 'fe96c8f8899d8d9408a4ad4268169619020dd211',
             '2de5e301d2969f227a50d3b4e0112cf5ebaf3dc7f358339856d3bfbfb8669415'),
            ('04ec30c60f8df16bb9680348879e6e8cd575facd', '9f88514278872196677027a96f9a6b86a8a7a631',
             '18b487dd93c71531cad2112f57e08d49a98680f80580853d97bc9cdad175db78'),
        )),
    )
    predecessors = {}
    for name, chain in transitions:
        before = images.image(chain[0][0], name, expected[name])
        after = before
        for parent, commit, fingerprint in chain:
            require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                    'named selector successor parent mismatch: ' + name)
            require(images.image(parent, name, digest(after)) == after,
                    'named selector successor preimage mismatch: ' + name)
            successor = images.image(commit, name, fingerprint)
            require(after != successor, 'redundant named selector successor: ' + name)
            after = successor
        require(read(name) == after, 'unreviewed named selector successor: ' + name)
        predecessors[name] = before
    return lambda path: predecessors[path] if path in predecessors else read(path)


def factory_source_predecessor_stage(read):
    constructor = owned_current_constructor_admission_stage(read)
    runtime = owned_current_dart_runtime_successor_stage(constructor.read_before)
    matching = owned_dart_matching_successor_stage(runtime.read_before)
    diagnostics = owned_staged_diagnostic_source_stage(matching.read_before)
    read = diagnostics.read_before
    current_image_admissions(read)

    class FactoryStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = tuple(row[0] for row in FACTORY_SOURCE_IMAGES)
        SUPPORT = tuple(row[0] for row in FACTORY_SOURCE_SUPPORT)

        def report(self):
            return dict(super().report(),
                source_stage='owned factory destination guard; activation identifies committed predecessor only',
                scope='Exact prior guard source retained; seven fixtures are outside old milestone inputs; live tests separate')

    data = dict(version=1, owner='DART-STARTUP-READING.2.24.2',
        activation_commit=PRODUCT_IMAGE_COMMIT,
        sources=[dict(path=name, before_sha256=before, current_sha256=current)
                 for name, before, current in FACTORY_SOURCE_IMAGES],
        support=[dict(path=name, sha256=identity) for name, identity in FACTORY_SOURCE_SUPPORT])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = FactoryStage(raw, digest(raw), data['owner'], PRODUCT_IMAGE_COMMIT, git, read)
    stage.constructor_admission = constructor
    stage.runtime_successor = runtime
    stage.matching_successor = matching
    stage.diagnostic_sources = diagnostics
    return stage


def falsify_owned_factory_source():
    stage = owned_factory_source_stage()
    rejected = []
    for name in stage.SOURCES:
        actual = stage.read(name)
        for label, candidate in (('appended', actual + b' '), ('missing', b''),
                                 ('prior', stage.before[name])):
            try:
                stage.restore(name, candidate)
            except ValueError as error:
                require(str(error) == 'unreviewed artifact CI source: ' + name,
                        'unrelated factory source rejection')
                rejected.append(name + ':' + label)
            else:
                raise ValueError('factory source corruption admitted')
    for name in stage.SOURCES + stage.SUPPORT:
        def corrupt(path):
            raw = stage.factory_input(path)
            return raw + b' ' if path == name else raw
        try:
            factory_source_predecessor_stage(corrupt)
        except ValueError as error:
            kind = 'source' if name in stage.SOURCES else 'support'
            require(str(error) == f'unreviewed artifact CI {kind}: {name}',
                    'unrelated factory input rejection')
            rejected.append(name + ':input')
        else:
            raise ValueError('factory input corruption admitted')
    return rejected


def owned_dart_action_source_stage(read=None, images=None):
    """Retain the alias and scanner stages beneath the reviewed parser repairs."""
    read = read_relative if read is None else read
    images = current_image_admissions(read) if images is None else images
    name = 'dart/lib/src/action/action_parser.dart'
    before_hash = '3814b6e2e50ab4ee9bd05f7c090417bc3c8cab18a908eae4e47beb9ffb8aa287'
    alias_hash = 'bc9a4eef55b2a71ccb350cc1a47b8c12cbe5fcfe123033b76de12fd3d85c8e29'
    after_hash = 'bb4277f30ae6d327df893873f53a22d19e07c38d5e7c7af01f968f183faf4db1'
    scanner_parent = '51bd556efc0760f06175e62bba39c4657531cd9e'
    scanner_commit = '6fd927d796196589ee5648af0c6f67373e896d48'
    mixed_parent = '2119a1c9bfb41fc7b1765150dd9cd439a1b3db79'
    mixed_commit = 'cd780538349471bb7c740771b18c99d9db776751'
    mixed_hash = '4cfc4cc1076242ddd3d35f600ce2c4bbc946cfc893aa85f03d2a629de14a0cc0'
    transitions = (
        ('SESSION-STARTUP-READING.34.3.2', 'daa99ed5789ad7d7b095e2a096ff5fe74af00ee7',
         '97f5808f370ee380316f896615d8e6f838bb8be8', 'b3b6fd61ece79e0db9d7a91f77d829b52fdc3c77ce9831eb6cac49441fbc8d58'),
        ('SESSION-STARTUP-READING.58.2.10', '1a58c6b21a1d432e265a26c6f08e8760dea0f976',
         'b9eda7d108a9ff211c40371aa6ebd313041843bd', '29308e3e9e3617887802fc65a023385953c1dbe9399ebf938c71ab3d5005c612'),
        ('SESSION-STARTUP-READING.58.2.8.1', 'b9eda7d108a9ff211c40371aa6ebd313041843bd',
         'd575a21e96189ecdf73a8bbfd9d1b6a7d7d3d170', 'f84e42091653c9fb4a89daa7e04e290739033f0a5828ff5a685661e9163cf756'),
        ('SESSION-STARTUP-READING.14.5', DIGIT_LABEL_CALL_PARENT, DIGIT_LABEL_CALL_COMMIT,
         '856be998975d759d49d5074199bfd4317f90b1634db4cae3f48dc6b0d20b64e0'),
    )
    scope = 'Source identity only; all committed images and historical results retained; live runtime proof separate'
    alias_admission = dict(owner='DART-STARTUP-READING.2.24.2',
        activation_commit=PRODUCT_IMAGE_COMMIT,
        sources=[dict(path=name, before_sha256=before_hash, current_sha256=alias_hash)],
        source_stage='owned current alias repair; activation identifies committed predecessor only',
        scope=scope)
    previous = next(row for row in images.report() if row['path'] == name)
    require(previous['activation_commit'] == PRODUCT_IMAGE_COMMIT
            and previous['current_sha256'] == before_hash,
            'Dart action source predecessor mismatch')
    scanner_transition = dict(owner='DART-STARTUP-READING.2.2.1',
        activation_commit=scanner_parent, source_commit=scanner_commit,
        before_sha256=alias_hash, current_sha256=after_hash)
    scanner_admission = dict(owner='DART-STARTUP-READING.2.5.2',
        activation_commit=PRODUCT_IMAGE_COMMIT,
        sources=[dict(path=name, before_sha256=before_hash, current_sha256=after_hash)],
        source_stage='committed scanner successor above the preserved alias inverse',
        scope=scope, previous_alias_admission=alias_admission,
        committed_scanner_transition=scanner_transition)

    class ActionStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES, SUPPORT = (name,), ()

        def report(self):
            return dict(super().report(),
                source_stage='committed parser successors above preserved scanner and alias stages',
                scope=scope,
                previous_alias_admission=alias_admission,
                committed_scanner_transition=scanner_transition,
                previous_scanner_admission=scanner_admission,
                committed_mixed_transition=dict(owner='DART-STARTUP-READING.2.9.1',
                    activation_commit=mixed_parent, source_commit=mixed_commit,
                    before_sha256=after_hash, current_sha256=mixed_hash),
                committed_parser_transitions=[
                    dict(owner=owner, activation_commit=parent, source_commit=commit,
                         current_sha256=fingerprint)
                    for owner, parent, commit, fingerprint in transitions])

    data = dict(version=1, owner='DART-STARTUP-READING.2.11.3',
        activation_commit=PRODUCT_IMAGE_COMMIT,
        sources=[dict(path=name, before_sha256=before_hash, current_sha256=transitions[-1][3])],
        support=[])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = ActionStage(raw, digest(raw), data['owner'], PRODUCT_IMAGE_COMMIT, git, read)
    old = b'      if (call == null) {\n        receiverEnd = segment.end;\n'
    new = b'''      if (call == null) {
        // A bare intermediate method must not become a final alias when its
        // prefix is reparsed. Only indexed values need this receiver fallback.
        if (!segment.text.endsWith(']')) {
          return ActionRawExpr(
            source: text,
            sourceSpan: _span(start, start + text.length),
            reason: 'invalid_fluent_chain',
          );
        }
        receiverEnd = segment.end;
'''
    before = stage.before[name]
    alias_source = images.image(scanner_parent, name, alias_hash)
    scanner_source = images.image(scanner_commit, name, after_hash)
    require(git('rev-parse', scanner_commit + '^1').strip() == scanner_parent.encode(),
            'Dart scanner source parent mismatch')
    require(before.count(old) == 1 and before.replace(old, new, 1) == alias_source,
            'Dart action source inverse mismatch')
    require(scanner_source.count(new) == 1
            and scanner_source == images.image(mixed_parent, name, after_hash),
            'Dart scanner source committed image mismatch')
    require(git('rev-parse', mixed_commit + '^1').strip() == mixed_parent.encode(),
            'Dart control-head source parent mismatch')
    current = images.image(mixed_commit, name, mixed_hash)
    for _, parent, commit, fingerprint in transitions:
        require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                'Dart action parser successor parent mismatch')
        require(images.image(parent, name, digest(current)) == current,
                'Dart action parser successor preimage mismatch')
        current = images.image(commit, name, fingerprint)
    require(current == read(name), 'Dart action parser successor image mismatch')
    return stage


def owned_dart_storage_source_stage(read=None, images=None):
    read = read_relative if read is None else read
    images = current_image_admissions(read) if images is None else images
    name = 'tools/test_dart_project_data_storage.sh'
    require(name not in images.rows, 'Dart storage source crosses image evolution')

    class StorageStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES, SUPPORT = (name,), ()

        def report(self):
            return dict(super().report(),
                source_stage='owned current Dart storage census; activation identifies committed predecessor only',
                scope='Source identity only; original historical input retained; live containment proof separate')

    data = dict(version=1, owner='DART-STARTUP-READING.2.24.2',
        activation_commit=PRODUCT_IMAGE_COMMIT,
        sources=[dict(path=name,
            before_sha256='a0366a7749aae0ca0154e39c3c8f1108053c1bd3a1ebc8a7f986bbbc2058ceff',
            current_sha256='c334095df4597746b88ba1e09efd00c82c479c1c811dd214dcb31b6c6a5942be')],
        support=[])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = StorageStage(raw, digest(raw), data['owner'], PRODUCT_IMAGE_COMMIT, git, read)
    expected = stage.before[name]
    for anchor, addition in (
            (b' dart/test/primary_cli_test.dart\n', b' dart/test/primary_cli_trace_levels_test.dart\n'),
            (b' dart/test/recursive_observation_contract_test.dart\n', b' dart/test/regex_brace_blocks_test.dart\n')):
        require(expected.count(anchor) == 1, 'Dart storage source anchor mismatch')
        expected = expected.replace(anchor, anchor + addition, 1)
    require(expected == read(name), 'Dart storage source inverse mismatch')
    return stage


def owned_rust_observation_source_stage(read=None, images=None):
    """Preserve the committed observation fixture without changing old results."""
    read = read_relative if read is None else read
    images = current_image_admissions(read) if images is None else images
    name = 'rust/linkedspec-runtime/tests/recursive_observation_contract.rs'
    read = offline_carrier_history(read, name)
    require(name not in images.rows, 'Rust observation source crosses image evolution')
    parent = '9f385ef63b9109ef5383f31391bc85b9a14ac541'
    commit = 'da42be2e949e55bf86680b0a2443c4339ddab06f'
    fingerprint = '57befdf00f8158ba138e8d1acc9340fbe18da0686d639765f4367921926de467'

    class ObservationStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES, SUPPORT = (name,), ()

        def report(self):
            return dict(super().report(),
                source_stage='owned current observation fixture repair; activation identifies committed predecessor only',
                scope='Source identity only; original diagnostic fixtures/results retained; current runtime proof separate')

    data = dict(version=1, owner='DART-STARTUP-READING.2.24.2',
        activation_commit=PRODUCT_IMAGE_COMMIT,
        sources=[dict(path=name,
            before_sha256='57caf58049aca5008ad8d03676b101c6a4704b4abe8eadeb24a976869d529b71',
            current_sha256=fingerprint)],
        support=[])
    raw = json.dumps(data, sort_keys=True).encode()
    stage = ObservationStage(raw, digest(raw), data['owner'], PRODUCT_IMAGE_COMMIT, git, read)
    expected = stage.before[name]
    for source in (
            b'r#"Top:: I { value = observe_recognition(observation["nested"], call(Child)) } Child::AND /x/"#',
            b'r#"Top:: I { value = observe_recognition(observation, dynamic_child) } Child::AND /x/"#'):
        require(expected.count(source) == 1, 'Rust observation fixture predecessor mismatch')
        expected = expected.replace(source, source.replace(b' } Child::AND', b' }\nChild::AND'), 1)
    anchor = b'    for (source, code) in [\n'
    controls = b'''    // A second rule header must start a physical line. Retain the compact
    // sources as grammar controls, separate from observation diagnostics.
    for source in [
        r#"Top:: I { value = observe_recognition(observation["nested"], call(Child)) } Child::AND /x/"#,
        r#"Top:: I { value = observe_recognition(observation, dynamic_child) } Child::AND /x/"#,
    ] {
        let parsed = parse_spec_with_user_functions(source).expect("parse compact header control");
        assert_eq!(
            parsed
                .rules
                .iter()
                .map(|rule| rule.header.label.as_str())
                .collect::<Vec<_>>(),
            ["Top"],
            "a mid-line Child token must not declare another rule",
        );
        let error = compile_source(source).expect_err("compact child header must reject");
        assert!(
            error.contains("unsupported body content") && error.contains("Child::AND /x/"),
            "expected the paragraph grammar rejection, got {error}",
        );
    }
    eprintln!("compact-header controls: only Top declared; unconsumed Child text rejected");

'''
    require(git('rev-parse', commit + '^1').strip() == parent.encode(),
            'Rust observation fixture successor parent mismatch')
    committed = images.image(parent, name, '8783f38bf1943fe8e24681299c6ac94a3a586ab6cff7f880a4fac84c6a1a4b7d')
    require(expected.count(anchor) == 1
            and expected.replace(anchor, controls + anchor, 1) == committed,
            'Rust observation fixture inverse mismatch')
    require(read(name) == images.image(commit, name, fingerprint),
            'unreviewed Rust observation fixture successor')
    return stage


def falsify_owned_source(stage_factory):
    stage = stage_factory()
    name = stage.SOURCES[0]
    actual = read_relative(name)
    rejected = []
    for label, candidate in (('appended', actual + b' '), ('missing', b''),
                             ('prior', stage.before[name])):
        try:
            stage.restore(name, candidate)
        except ValueError as error:
            require(str(error) == 'unreviewed artifact CI source: ' + name,
                    'unrelated owned source rejection')
            rejected.append(label)
        else:
            raise ValueError('owned source corruption admitted')
    def corrupt(path):
        return actual + b' ' if path == name else read_relative(path)
    try:
        stage_factory(corrupt)
    except ValueError as error:
        require(str(error) == 'unreviewed artifact CI source: ' + name,
                'unrelated owned input rejection')
        rejected.append('input')
    else:
        raise ValueError('owned input corruption admitted')
    return rejected


def falsify_owned_dart_action_source():
    return falsify_owned_source(owned_dart_action_source_stage)


def falsify_owned_dart_storage_source():
    return falsify_owned_source(owned_dart_storage_source_stage)


def falsify_owned_rust_observation_source():
    return falsify_owned_source(owned_rust_observation_source_stage)


def owned_progressive_source_stage(read=None, images=None):
    read = read_relative if read is None else read
    read = offline_carrier_history(read, 'rust/linkedspec-runtime/tests/progressive_span_dispatch_contract.rs')
    images = current_image_admissions(read) if images is None else images
    names = tuple(row[0] for row in PROGRESSIVE_SOURCE_IMAGES)
    protected = set(images.rows) | set(RUST_NUMERIC_IMAGES) | {
        DART_SIGNED_SOURCE, PHASE0_FIXTURE, 'tools/run_ci_local.sh',
        'tools/test_perl_project_data_storage.sh',
        'tools/check_public_aggregate_selector_surface.py',
    }
    require(not set(names) & protected, 'progressive source view crosses existing evolution')

    class ProgressiveStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES, SUPPORT = names, PROGRESSIVE_SOURCE_SUPPORT

        def report(self):
            return dict(super().report(),
                source_stage='owned current progressive inputs; activation identifies committed predecessors only',
                scope='Historical source integrity only; prior executions/results unchanged; current runtime admission separate')

    data = dict(version=1, owner='DART-STARTUP-READING.2.24.2',
        activation_commit=PRODUCT_IMAGE_COMMIT,
        sources=[dict(path=name, before_sha256=before, current_sha256=after)
                 for name, before, after in PROGRESSIVE_SOURCE_IMAGES],
        support=[dict(path=PROGRESSIVE_SOURCE_SUPPORT[0], sha256=PROGRESSIVE_SUPPORT_SHA256)])
    raw = json.dumps(data, sort_keys=True).encode()
    return ProgressiveStage(raw, digest(raw), data['owner'], PRODUCT_IMAGE_COMMIT, git, read)


def falsify_owned_progressive_sources():
    stage = owned_progressive_source_stage()
    rejected = []
    for name in stage.SOURCES:
        actual = read_relative(name)
        require(actual != stage.before[name], 'ineffective progressive source transition')
        for label, candidate in (('appended', actual + b' '), ('missing', b''),
                                 ('prior', stage.before[name])):
            try:
                stage.restore(name, candidate)
            except ValueError as error:
                require(str(error) == 'unreviewed artifact CI source: ' + name,
                        'unrelated progressive source rejection')
                rejected.append(name + ':' + label)
            else:
                raise ValueError('progressive source corruption admitted')
    for name in stage.SOURCES + stage.SUPPORT:
        def corrupt(path):
            actual = read_relative(path)
            return actual + b' ' if path == name else actual
        try:
            owned_progressive_source_stage(corrupt)
        except ValueError as error:
            kind = 'source' if name in stage.SOURCES else 'support'
            require(str(error) == f'unreviewed artifact CI {kind}: {name}',
                    'unrelated progressive input rejection')
            rejected.append(name + ':input')
        else:
            raise ValueError('progressive input corruption admitted')
    return rejected


def ram_ci_inverse(read=None, *, legacy=False):
    read = read_relative if read is None else read
    current_image_admissions(read)
    if legacy:
        return _IMAGE_MODULE.RamCIInverse(read(RAM_CI_TABLE), RAM_CI_TABLE_SHA256,
                                        RAM_CI_OWNER, RAM_CI_ACTIVATION, git, read)
    read = owned_factory_source_stage(read).read_before
    current = owned_dart_ci_stage(read)
    task_indexes = task_index_ci_stage(current.read_before)
    declarations = declaration_ci_stage(task_indexes.read_before)
    monitor = monitor_ci_stage(declarations.read_before)
    policy = artifact_ci_stage(monitor.read_before)
    prior = _IMAGE_MODULE.RamCIInverse(read(RAM_CI_TABLE), RAM_CI_TABLE_SHA256,
                                    RAM_CI_OWNER, RAM_CI_ACTIVATION, git, policy.read_before)
    earlier = _IMAGE_MODULE.ComposedCIInverse(monitor, _IMAGE_MODULE.ComposedCIInverse(policy, prior))
    previous = _IMAGE_MODULE.ComposedCIInverse(declarations, earlier)
    historical = _IMAGE_MODULE.ComposedCIInverse(task_indexes, previous)
    return _IMAGE_MODULE.ComposedCIInverse(current, historical)


def verify_governance_evolution(source, contents, historical_hash):
    require(source == "tools/run_ci_local.sh", f"unapproved governance source: {source}")
    inverse = ram_ci_inverse()
    historical = inverse.prior
    result = verify_governance_precursor(source, inverse.restore(contents), historical_hash)
    result.update(current=digest(contents), ram_preflight_owner=RAM_CI_OWNER,
                  ram_preflight_evolution=inverse.report(),
                  generated_artifact_policy_evolution=historical.prior.prior.prior.policy.report(),
                  monitor_retention_ci_evolution=historical.prior.prior.policy.report(),
                  generated_artifact_declaration_evolution=historical.prior.policy.report(),
                  task_index_source_evolution=historical.policy.report(),
                  dart_format_ci_evolution=inverse.policy.report())
    return result


def verify_governance_precursor(source, contents, historical_hash):
    require(source == "tools/run_ci_local.sh", f"unapproved governance source: {source}")
    normalized = contents
    # Strip the later insertions first: their anchors are earlier owned additions.
    insertions = (
        TASK_EVIDENCE_CI_INSERTIONS
        + RESTORATION_CI_INSERTIONS
        + SIGNED_ARRAY_SELECTOR_CI_INSERTIONS
        + PRIVATE_FACTORY_FIXTURE_CI_INSERTIONS
        + KNOWLEDGE_HEADER_GATE_CI_INSERTIONS
        + SCALAR_RECEIVER_COPY_CI_INSERTIONS
        + RAW_READINESS_CI_INSERTIONS
        + ARTIFACT_CI_INSERTIONS
        + NORMALIZATION_CI_INSERTIONS
        + PUSH_CI_INSERTIONS
        + COMPOSED_CI_INSERTIONS
        + CI_INSERTIONS
    )
    for anchor, insertion in insertions:
        require(normalized.count(anchor + insertion) == 1,
                f"governance registration mismatch: {source}")
        normalized = normalized.replace(anchor + insertion, anchor, 1)
    require(digest(normalized) == historical_hash,
            f"unreviewed governance drift: {source}")
    return {"path": source, "historical": historical_hash,
            "current": digest(contents), "owner": GOVERNANCE_OWNER,
            "additional_owner": COMPOSED_GOVERNANCE_OWNER,
            "runtime_repair_owner": PUSH_REPAIR_OWNER,
            "source_correction_owner": NORMALIZATION_CORRECTION_OWNER,
            "artifact_recovery_owner": ARTIFACT_RECOVERY_OWNER,
            "raw_readiness_owner": RAW_READINESS_OWNER,
            "scalar_receiver_copy_owner": SCALAR_RECEIVER_COPY_OWNER,
            "knowledge_header_gate_owner": KNOWLEDGE_HEADER_GATE_OWNER,
            "private_factory_fixture_owner": PRIVATE_FACTORY_FIXTURE_OWNER,
            "signed_array_selector_owner": SIGNED_ARRAY_SELECTOR_OWNER,
            "restoration_owner": "TYPE-REFERENCE-BOOK.1.2.20.1.10",
            "execution_preflight_owner": "TYPE-REFERENCE-BOOK.1.2.20.1.20",
            "task_evidence_owner": TASK_EVIDENCE_CI_OWNER,
            "scope": "exact anchored checker/input registration; original CI bytes preserved"}


SELECTOR_LITERAL_PATTERN_UPDATES = (
    (b'r"(?<![A-Za-z0-9_])(?:array|hash)\\([ \\t]*[A-Za-z_][A-Za-z0-9_]*[ \\t]*\\)"',
     b'r"(?<![A-Za-z0-9_])(?:array|hash)\\([ \\t]*(?!(?:true|false|undef)[ \\t]*\\))[A-Za-z_][A-Za-z0-9_]*[ \\t]*\\)"'),
    (b'r"(?<![A-Za-z0-9_])(?:array|hash)[ \\t]*\\([ \\t]*[A-Za-z_][A-Za-z0-9_]*[ \\t]*\\)"',
     b'r"(?<![A-Za-z0-9_])(?:array|hash)[ \\t]*\\([ \\t]*(?!(?:true|false|undef)[ \\t]*\\))[A-Za-z_][A-Za-z0-9_]*[ \\t]*\\)"'),
)


def verify_selector_governance_evolution(source, contents, historical_hash):
    require(source == "tools/check_public_aggregate_selector_surface.py",
            f"unapproved selector governance source: {source}")
    current_image = digest(contents)
    for original_pattern, literal_pattern in SELECTOR_LITERAL_PATTERN_UPDATES:
        require(contents.count(literal_pattern) == 1,
                f"selector governance registration mismatch: {source}")
        contents = contents.replace(literal_pattern, original_pattern, 1)
    before = b"EXPECTED_CLASSIFIED_REFERENCE_COUNT = 36\n"
    after = b"EXPECTED_CLASSIFIED_REFERENCE_COUNT = 40\n"
    require(contents.count(after) == 1,
            f"selector governance registration mismatch: {source}")
    normalized = contents.replace(after, before, 1)
    require(digest(normalized) == historical_hash,
            f"unreviewed selector governance drift: {source}")
    return {"path": source, "historical": historical_hash,
            "current": current_image, "owner": SCALAR_RECEIVER_COPY_OWNER,
            "literal_owner": "TYPE-REFERENCE-BOOK.1.2.20.1.13.2",
            "scope": "exact public census and literal-token inverses; every original checker byte preserved"}


def signature_subtest(contents):
    start = b"subtest 'actionir_statement_split_core_requires_newline_or_semicolon_boundaries' => sub {\n"
    following = b"subtest 'actionir_canonical_events_require_avoids_core_load_until_build' => sub {\n"
    require(contents.count(start) == contents.count(following) == 1,
            "signature regression marker mismatch: t/phase0_regression.t")
    first = contents.index(start)
    end = contents.index(following, first)
    return contents[first:end]


def restore_raw_readiness_oracles(contents):
    path = "docs/checkpoints/" + RAW_READINESS_OWNER + "-compatibility-oracles.json"
    table = json.loads(read_relative(path))
    expected = ("emit_context_meta_exposes_language_agnostic_readiness",
                "emit_context_meta_exposes_language_agnostic_blocker_statements",
                "return_descriptor_exposes_action_rewriter_migration_summary",
                "return_descriptor_exposes_action_rewriter_migration_blocker_type_breakdown",
                "method_empty_action_return_with_leading_space_args_stays_balanced")
    require(tuple(row["subtest"] for row in table["subtests"]) == expected
            and sum(len(row["assertions"]) for row in table["subtests"]) == 14,
            "raw-readiness oracle table mismatch: t/phase0_regression.t")
    for row in table["subtests"]:
        marker = ("subtest '" + row["subtest"] + "' => sub {\n").encode()
        require(contents.count(marker) == 1,
                "raw-readiness oracle marker mismatch: t/phase0_regression.t")
        start = contents.index(marker)
        end = contents.find(b"\nsubtest ", start + len(marker))
        require(end >= 0, "raw-readiness oracle boundary mismatch: t/phase0_regression.t")
        block = contents[start:end]
        for pair in row["assertions"]:
            old, new = pair["before"].encode(), pair["after"].encode()
            require(old != new and block.count(new) == 1,
                    "raw-readiness oracle assertion mismatch: t/phase0_regression.t")
            block = block.replace(new, old, 1)
        contents = contents[:start] + block + contents[end:]
    return contents


def boundary_recurrence(contents):
    marker = b"subtest 'quoted_boundary_atoms_survive_nested_value_serialization' => sub {\n"
    anchor = b"subtest 'anonymous_capture_take_until_cursor_helper_reads_and_advances_through_current_parser_position' => sub {\n"
    require(contents.count(marker) == contents.count(anchor) == 1,
            "boundary recurrence marker mismatch: t/phase0_regression.t")
    start = contents.index(marker)
    end = contents.index(anchor, start)
    return contents[start:end]


def restore_boundary_recurrence(source, contents):
    before = git("show", f"{BOUNDARY_AFTER}:{source}")
    after = git("show", f"{BOUNDARY_RECURRENCE_AFTER}:{source}")
    insertion = boundary_recurrence(after)
    require(after.replace(insertion, b"", 1) == before,
            f"unreviewed boundary recurrence history: {source}")
    require(contents.count(insertion) == 1,
            f"boundary recurrence registration mismatch: {source}")
    return contents.replace(insertion, b"", 1)


def restore_compiler_scanner_mock(source, contents):
    before = git("show", f"{COMPILER_MEMBERSHIP_BEFORE}:{source}")
    after = git("show", f"{COMPILER_MEMBERSHIP_AFTER}:{source}")
    require(after.count(COMPILER_SCAN_AFTER) == 1 and
            after.replace(COMPILER_SCAN_AFTER, COMPILER_SCAN_BEFORE, 1) == before,
            f"unreviewed compiler scanner mock history: {source}")
    require(contents.count(COMPILER_SCAN_AFTER) == 1,
            f"compiler scanner mock registration mismatch: {source}")
    return contents.replace(COMPILER_SCAN_AFTER, COMPILER_SCAN_BEFORE, 1)



def drop_generated_table(source):
    raw = read_relative(DROP_GENERATED_TABLE)
    require(digest(raw) == DROP_GENERATED_TABLE_SHA256,
            "drop inverse table identity mismatch: " + source)
    table = json.loads(gzip.decompress(raw))
    require(table["version"] == 1 and table["owner"] == DROP_GENERATED_OWNER and
            table["source"] == source == "t/phase0_regression.t" and
            table["before_revision"] == DROP_GENERATED_BEFORE and
            len(table["hunks"]) == len({item["id"] for item in table["hunks"]}) == 2,
            "drop inverse owner/population mismatch: " + source)
    rebuilt = git("show", f"{DROP_GENERATED_BEFORE}:{source}")
    require(digest(rebuilt) == table["before_sha256"], "drop inverse base mismatch: " + source)
    for item in table["hunks"]:
        old, new = item["before"].encode(), item["after"].encode()
        require(old and new and old != new and rebuilt.count(old) == 1,
                "drop inverse reconstruction mismatch: " + source)
        rebuilt = rebuilt.replace(old, new, 1)
    require(digest(rebuilt) == table["after_sha256"], "drop inverse reconstruction mismatch: " + source)
    return table


def count_first_table(source):
    raw = read_relative(COUNT_FIRST_TABLE)
    require(digest(raw) == COUNT_FIRST_TABLE_SHA256,
            "count/first inverse table identity mismatch: " + source)
    table = json.loads(raw)
    require(table["version"] == 1 and table["owner"] == COUNT_FIRST_OWNER and
            table["source"] == source == "t/phase0_regression.t" and
            table["before_revision"] == COUNT_FIRST_BEFORE and
            len(table["hunks"]) == len({item["id"] for item in table["hunks"]}) == 10,
            "count/first inverse owner/population mismatch: " + source)
    rebuilt = git("show", f"{COUNT_FIRST_BEFORE}:{source}")
    require(digest(rebuilt) == table["before_sha256"],
            "count/first inverse base mismatch: " + source)
    for item in table["hunks"]:
        old, new = item["before"].encode(), item["after"].encode()
        require(old and new and old != new and rebuilt.count(old) == 1,
                "count/first inverse reconstruction mismatch: " + source)
        rebuilt = rebuilt.replace(old, new, 1)
    require(digest(rebuilt) == table["after_sha256"],
            "count/first inverse reconstruction mismatch: " + source)
    return table


def restore_count_first_regressions(source, contents):
    # Older falsifiers intentionally supply their original pre-selection stage.
    # The final historical comparison still rejects every unregistered edit.
    if COUNT_FIRST_MARKER not in contents:
        return contents
    for item in reversed(count_first_table(source)["hunks"]):
        old, new = item["before"].encode(), item["after"].encode()
        require(contents.count(new) == 1,
                "count/first regression registration mismatch: " + source)
        contents = contents.replace(new, old, 1)
    return contents


def restore_drop_generated_regressions(source, contents):
    # Earlier-stage falsifiers deliberately supply pre-drop source. The final
    # historical byte/hash comparison still rejects every unregistered edit.
    if DROP_GENERATED_MARKER not in contents:
        return contents
    table = drop_generated_table(source)
    for item in reversed(table["hunks"]):
        old, new = item["before"].encode(), item["after"].encode()
        require(contents.count(new) == 1, "drop regression registration mismatch: " + source)
        contents = contents.replace(new, old, 1)
    return contents


def scalar_numeric_table(source):
    raw = read_relative(SCALAR_NUMERIC_TABLE)
    require(digest(raw) == SCALAR_NUMERIC_TABLE_SHA256,
            "numeric inverse table identity mismatch: " + source)
    table = json.loads(gzip.decompress(raw))
    require(table["version"] == 1 and table["owner"] == SCALAR_NUMERIC_OWNER and
            table["source"] == source == "t/phase0_regression.t" and
            table["before_revision"] == SCALAR_NUMERIC_BEFORE and
            len(table["hunks"]) == len({row["id"] for row in table["hunks"]}) == 22,
            "numeric inverse owner/population mismatch: " + source)
    rebuilt = git("show", f"{SCALAR_NUMERIC_BEFORE}:{source}")
    require(digest(rebuilt) == table["before_sha256"],
            "numeric inverse base mismatch: " + source)
    for row in table["hunks"]:
        old, new = row["before"].encode(), row["after"].encode()
        require(old and new and old != new and rebuilt.count(old) == 1,
                "numeric inverse reconstruction mismatch: " + source)
        rebuilt = rebuilt.replace(old, new, 1)
    require(digest(rebuilt) == table["after_sha256"],
            "numeric inverse reconstruction mismatch: " + source)
    return table


def restore_scalar_numeric_regressions(source, contents):
    # Older-stage falsifiers deliberately supply pre-numeric source. The complete
    # historical comparison still rejects every unregistered older-stage edit.
    if SCALAR_NUMERIC_MARKER not in contents:
        return contents
    table = scalar_numeric_table(source)
    for row in reversed(table["hunks"]):
        old, new = row["before"].encode(), row["after"].encode()
        require(contents.count(new) == 1,
                "numeric regression registration mismatch: " + source)
        contents = contents.replace(new, old, 1)
    return contents


def restore_evaluated_value_regressions(source, contents):
    raw = read_relative(EVALUATED_VALUES_TABLE)
    require(digest(raw) == EVALUATED_VALUES_TABLE_SHA256,
            "evaluated-value inverse table identity mismatch: " + source)
    table = json.loads(raw)
    require(table["version"] == 1 and table["owner"] == EVALUATED_VALUES_OWNER and
            table["source"] == source == "t/phase0_regression.t" and
            table["before_revision"] == EVALUATED_VALUES_BEFORE,
            "evaluated-value inverse owner mismatch: " + source)
    before = git("show", f"{EVALUATED_VALUES_BEFORE}:{source}")
    require(digest(before) == table["before_sha256"],
            "evaluated-value inverse base mismatch: " + source)
    rebuilt = before
    for row in table["hunks"]:
        old, new = row["before"].encode(), row["after"].encode()
        require(old and new and old != new and rebuilt.count(old) == 1,
                "evaluated-value inverse reconstruction mismatch: " + source)
        rebuilt = rebuilt.replace(old, new, 1)
    require(digest(rebuilt) == table["after_sha256"],
            "evaluated-value inverse reconstruction mismatch: " + source)
    for row in table["hunks"]:
        old, new = row["before"].encode(), row["after"].encode()
        require(contents.count(new) == 1,
                "evaluated-value regression registration mismatch: " + source)
        contents = contents.replace(new, old, 1)
    return contents


def verify_signature_regression_evolution(source, contents, historical_hash):
    require(source == "t/phase0_regression.t", f"unapproved signature regression source: {source}")
    before = git("show", f"{SIGNATURE_BEFORE}:{source}")
    after = git("show", f"{SIGNATURE_AFTER}:{source}")
    current_hash = digest(contents)
    contents = restore_count_first_regressions(source, contents)
    contents = restore_drop_generated_regressions(source, contents)
    contents = restore_scalar_numeric_regressions(source, contents)
    contents = restore_evaluated_value_regressions(source, contents)
    contents = restore_compiler_scanner_mock(source, contents)
    contents = restore_boundary_recurrence(source, contents)
    require(contents.count(OCCURRENCE_INSERTION + OCCURRENCE_ANCHOR) == 1,
            f"occurrence regression registration mismatch: {source}")
    prior = restore_raw_readiness_oracles(contents).replace(OCCURRENCE_INSERTION + OCCURRENCE_ANCHOR,
                             OCCURRENCE_ANCHOR, 1)
    require(prior == after, f"unreviewed signature-regression drift: {source}")
    # Replace only the exact owned subtest, including its fixed/dynamic plan change.
    normalized = prior.replace(signature_subtest(after), signature_subtest(before), 1)
    require(normalized == before and digest(normalized) == historical_hash,
            f"unreviewed signature-regression history: {source}")
    return {"path": source, "historical": historical_hash, "current": current_hash,
            "owner": SIGNATURE_REPAIR_OWNER, "reconciliation_owner": NORMALIZATION_CORRECTION_OWNER,
            "occurrence_repair_owner": OCCURRENCE_REPAIR_OWNER,
            "raw_readiness_owner": RAW_READINESS_OWNER,
            "boundary_recurrence_owner": BOUNDARY_RECURRENCE_OWNER,
            "boundary_recurrence_before_revision": BOUNDARY_AFTER,
            "boundary_recurrence_after_revision": BOUNDARY_RECURRENCE_AFTER,
            "count_first_owner": COUNT_FIRST_OWNER,
            "count_first_input": COUNT_FIRST_TABLE,
            "count_first_table_sha256": COUNT_FIRST_TABLE_SHA256,
            "count_first_before_revision": COUNT_FIRST_BEFORE,
            "drop_generated_owner": DROP_GENERATED_OWNER,
            "drop_generated_input": DROP_GENERATED_TABLE,
            "drop_generated_table_sha256": DROP_GENERATED_TABLE_SHA256,
            "drop_generated_before_revision": DROP_GENERATED_BEFORE,
            "scalar_numeric_owner": SCALAR_NUMERIC_OWNER,
            "scalar_numeric_input": SCALAR_NUMERIC_TABLE,
            "scalar_numeric_table_sha256": SCALAR_NUMERIC_TABLE_SHA256,
            "scalar_numeric_before_revision": SCALAR_NUMERIC_BEFORE,
            "evaluated_values_owner": EVALUATED_VALUES_OWNER,
            "evaluated_values_input": EVALUATED_VALUES_TABLE,
            "evaluated_values_table_sha256": EVALUATED_VALUES_TABLE_SHA256,
            "evaluated_values_before_revision": EVALUATED_VALUES_BEFORE,
            "compiler_membership_owner": COMPILER_MEMBERSHIP_OWNER,
            "compiler_membership_reconciliation_owner": COMPILER_MEMBERSHIP_RECONCILIATION_OWNER,
            "compiler_membership_before_revision": COMPILER_MEMBERSHIP_BEFORE,
            "compiler_membership_after_revision": COMPILER_MEMBERSHIP_AFTER,
            "before_revision": SIGNATURE_BEFORE, "after_revision": SIGNATURE_AFTER,
            "scope": "exact count/first guard-golden inverse followed by owner-bound evaluated-value test inverse, committed compiler-scanner mock-entry replacement, nested-boundary insertion, fourteen metadata assertion replacements, occurrence regression insertion and committed signature subtest/plan replacement; original Phase0 bytes recovered"}


def numeric_support_reader(read, images):
    actual = read(NUMERIC_SUPPORT_SOURCE)
    current = images.image(PRODUCT_IMAGE_COMMIT, NUMERIC_SUPPORT_SOURCE, NUMERIC_SUPPORT_CURRENT)
    require(actual == current, 'unreviewed current Rust numeric support: ' + NUMERIC_SUPPORT_SOURCE)
    previous = images.image(NUMERIC_SUPPORT_PRIOR, NUMERIC_SUPPORT_SOURCE,
                            RUST_NUMERIC_SUPPORT[NUMERIC_SUPPORT_SOURCE])
    predecessors = {NUMERIC_SUPPORT_SOURCE: previous}
    successors = (
        ('rust/linkedspec-core/src/types.rs', '791a1f093a5bbdaf5050b1fe8243543222492ef7',
         'e7eb81e9377a5cfc7a0ea571bbb57c6d1f97c62f', '3c931a22546dc3f4f9be485de004bfe08a38a46d27488dd1e07f3813decdaa5b'),
        ('rust/linkedspec-runtime/src/spec_parser.rs', 'fc7684991ac5b0565fca37bdaeeee1090f3fa08d',
         '4c3030890978c824fa304590637dcfcc1be6dfe7', '5ebefa33cd8143fa09f0b532e338aad0a5abe7f0874915b58c1329c91ebb0292'),
    )
    for path, parent, commit, fingerprint in successors:
        require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                'numeric support successor parent mismatch: ' + path)
        require(read(path) == images.image(commit, path, fingerprint),
                'unreviewed current Rust numeric support: ' + path)
        predecessors[path] = images.image(parent, path, RUST_NUMERIC_SUPPORT[path])
    def preceding(name):
        return predecessors[name] if name in predecessors else read(name)
    return preceding, dict(owner='DART-STARTUP-READING.2.24.2', path=NUMERIC_SUPPORT_SOURCE,
        source_commit=PRODUCT_IMAGE_COMMIT, prior_commit=NUMERIC_SUPPORT_PRIOR,
        before_sha256=digest(previous), actual_current_sha256=digest(actual),
        scope='Exact committed numeric-support source transition; original numeric support inputs and denials preserved')


def falsify_current_numeric_support(images):
    current = read_relative(NUMERIC_SUPPORT_SOURCE)
    previous = images.image(NUMERIC_SUPPORT_PRIOR, NUMERIC_SUPPORT_SOURCE,
                            RUST_NUMERIC_SUPPORT[NUMERIC_SUPPORT_SOURCE])
    rejected = []
    for label, candidate in (('source-appended', current + b'\n// unreviewed\n'),
                             ('source-missing', b''), ('prior-stage', previous)):
        try:
            numeric_support_reader(
                lambda name: candidate if name == NUMERIC_SUPPORT_SOURCE else read_relative(name), images)
        except ValueError as error:
            require(str(error) == 'unreviewed current Rust numeric support: ' + NUMERIC_SUPPORT_SOURCE,
                    'unrelated numeric support rejection: ' + label)
            rejected.append(label)
        else:
            raise ValueError('numeric support corruption admitted: ' + label)
    return rejected


def falsify_first_image_evolution_overlap():
    cargo = ('rust/Cargo.toml', '2aeed31ff571025cff1040593015683400caa7c0',
             RUST_NUMERIC_IMAGES['rust/Cargo.toml'][0], RUST_NUMERIC_IMAGES['rust/Cargo.toml'][2])
    try:
        product_first_image_admissions((*PRODUCT_FIRST_IMAGES, cargo))
    except ValueError as error:
        require(str(error) == 'product first image crosses existing evolution',
                'unrelated first-image evolution rejection')
        return ['existing-numeric-evolution']
    raise ValueError('first image bypasses an existing evolution verifier')


def _storage_manifest_inverse(actual, previous, additions, reason):
    before = _IMAGE_MODULE.strict_json(previous)
    after = _IMAGE_MODULE.strict_json(actual)
    keys = {'schema_version', 'owner', 'kind', 'owners'}
    require(isinstance(before, dict) and isinstance(after, dict)
            and set(before) == set(after) == keys, reason)
    require({key: before[key] for key in keys - {'owners'}} ==
            {key: after[key] for key in keys - {'owners'}}
            and isinstance(before['owners'], list)
            and not set(additions) & set(before['owners'])
            and after['owners'] == sorted(before['owners'] + list(additions)), reason)
    return previous


def _perl_storage_manifest_inverse(actual, previous):
    return _storage_manifest_inverse(actual, previous, PERL_STORAGE_ADDITIONS,
                                      'Perl storage manifest additions')


def perl_storage_support_reader(read, images):
    actual = read(PERL_STORAGE_MANIFEST)
    require(digest(actual) == PERL_STORAGE_MANIFEST_AFTER,
            'unreviewed current Perl storage manifest')
    previous = images.image(PRODUCT_IMAGE_COMMIT, PERL_STORAGE_MANIFEST,
                            PERL_STORAGE_MANIFEST_BEFORE)
    restored = _perl_storage_manifest_inverse(actual, previous)
    def preceding(name):
        return restored if name == PERL_STORAGE_MANIFEST else read(name)
    return preceding, dict(owner='DART-STARTUP-READING.2.24.2', path=PERL_STORAGE_MANIFEST,
        activation_commit=PRODUCT_IMAGE_COMMIT, before_sha256=digest(previous),
        actual_current_sha256=digest(actual), added_owners=list(PERL_STORAGE_ADDITIONS),
        source_stage='owned current manifest bytes; activation identifies committed predecessor only',
        scope='Exact five-owner addition inverse; current census and every older storage denial remain separate')


def falsify_perl_storage_support(images):
    read = owned_factory_source_stage().read_before
    actual = read(PERL_STORAGE_MANIFEST)
    previous = images.image(PRODUCT_IMAGE_COMMIT, PERL_STORAGE_MANIFEST,
                            PERL_STORAGE_MANIFEST_BEFORE)
    rejected = []
    for label, candidate in (('source-appended', actual + b' '),
                             ('source-missing', b''), ('prior-stage', previous)):
        try:
            perl_storage_support_reader(
                lambda name: candidate if name == PERL_STORAGE_MANIFEST else read(name), images)
        except ValueError as error:
            require(str(error) == 'unreviewed current Perl storage manifest',
                    'unrelated current storage rejection: ' + label)
            rejected.append(label)
        else:
            raise ValueError('current storage manifest corruption admitted: ' + label)
    data = _IMAGE_MODULE.strict_json(actual)
    for label in ('owner', 'missing-old-owner', 'duplicate', 'replacement'):
        candidate = json.loads(json.dumps(data))
        if label == 'owner':
            candidate['owner'] = 'DART-STARTUP-READING.2.24.2'
        elif label == 'missing-old-owner':
            candidate['owners'].remove(_IMAGE_MODULE.strict_json(previous)['owners'][0])
        elif label == 'duplicate':
            candidate['owners'].append(candidate['owners'][-1])
        else:
            candidate['owners'][0] = 't/unreviewed-storage.t'
        try:
            _perl_storage_manifest_inverse(json.dumps(candidate).encode(), previous)
        except ValueError as error:
            require(str(error) == 'Perl storage manifest additions',
                    'unrelated storage addition rejection: ' + label)
            rejected.append(label)
        else:
            raise ValueError('storage addition corruption admitted: ' + label)
    return rejected


def restore_perl_storage_inventory(source, contents, read=None):
    read = read_relative if read is None else read
    raw = read(STORAGE_INVENTORY_TABLE)
    require(digest(raw) == STORAGE_INVENTORY_TABLE_SHA256,
            'unreviewed Perl storage inventory table')
    table = json.loads(gzip.decompress(raw))
    require(table['schema_version'] == 1 and table['owner'] == STORAGE_INVENTORY_OWNER
            and source == table['path'] == 'tools/test_perl_project_data_storage.sh',
            'unreviewed Perl storage inventory owner')

    def decode(row):
        raw = base64.b64decode(row['base64'], validate=True)
        require(digest(raw) == row['sha256'], 'unreviewed Perl storage inventory packet')
        return raw

    require(contents == decode(table['after']), 'unreviewed Perl storage inventory source')
    require(set(table['support']) == {'tools/check_project_storage_inventory.pl',
                                    'doctrine/project_data_storage/perl_temporary_owners.json'},
            'unreviewed Perl storage inventory support population')
    for name, row in table['support'].items():
        require(read(name) == decode(row), 'unreviewed Perl storage inventory support: ' + name)
    return decode(table['before'])


def verify_perl_storage_evolution(source, contents, historical_hash, read=None):
    prior = restore_perl_storage_inventory(source, contents, read)
    result = verify_perl_storage_census_evolution(source, prior, historical_hash)
    result.update(current=digest(contents), inventory_owner=STORAGE_INVENTORY_OWNER,
                  inventory_table_sha256=STORAGE_INVENTORY_TABLE_SHA256,
                  scope='exact reviewed manifest/source stage, then original 27-to-29 census inverse; runtime proof separate')
    return result


def verify_perl_storage_census_evolution(source, contents, historical_hash):
    require(source == "tools/test_perl_project_data_storage.sh",
            f"unapproved Perl storage source: {source}")
    normalized = contents
    for historical, current in PERL_STORAGE_REPLACEMENTS:
        require(normalized.count(current) == 1,
                f"Perl storage registration mismatch: {source}")
        normalized = normalized.replace(current, historical, 1)
    require(digest(normalized) == historical_hash,
            f"unreviewed Perl storage drift: {source}")
    return {"path": source, "historical": historical_hash,
            "current": digest(contents), "owner": PUSH_REPAIR_OWNER,
            "knowledge_header_gate_owner": KNOWLEDGE_HEADER_GATE_OWNER,
            "scope": "exact 27-to-29 census and two allocator memberships; original bytes preserved"}


def restore_contract_factory_capture(source, contents):
    """Admit only the two named committed whole-file factory changes.

    This is historical byte reconciliation, never a fresh runtime assertion.
    Any later or foreign source edit requires its own reviewed inverse.
    """
    before = git("show", f"{CONTRACT_CAPTURE_BEFORE}:{source}")
    dependencies = git("show", f"{CONTRACT_CAPTURE_DEPENDENCIES}:{source}")
    after = git("show", f"{CONTRACT_CAPTURE_AFTER}:{source}")
    require(before == git("show", f"{BOUNDARY_AFTER}:{source}") and
            before == git("show", f"{CONTRACT_CAPTURE_DEPENDENCIES}^1:{source}") and
            dependencies == git("show", f"{CONTRACT_CAPTURE_AFTER}^1:{source}") and
            before != dependencies and dependencies != after,
            f"unreviewed Contracts factory capture history: {source}")
    require(contents == after,
            f"unreviewed Contracts factory capture drift: {source}")
    return before


def verify_boundary_contract_evolution(source, contents, historical_hash):
    require(source == "perl/LinkedSpec/ActionIR/Contracts.pm",
            f"unapproved boundary contract source: {source}")
    current_hash = digest(contents)
    contents = restore_contract_factory_capture(source, contents)
    before = git("show", f"{BOUNDARY_BEFORE}:{source}")
    after = git("show", f"{BOUNDARY_AFTER}:{source}")
    require(digest(before) == historical_hash,
            f"unreviewed boundary contract history: {source}")
    require(contents.count(BOUNDARY_IMPORT) == 1 and
            contents.count(BOUNDARY_LOOP_AFTER) == 1,
            f"boundary contract registration mismatch: {source}")
    normalized = contents.replace(BOUNDARY_IMPORT, b"", 1).replace(
        BOUNDARY_LOOP_AFTER, BOUNDARY_LOOP_BEFORE, 1)
    require(normalized == before and contents == after,
            f"unreviewed boundary contract drift: {source}")
    return {"path": source, "historical": historical_hash, "current": current_hash,
            "owner": BOUNDARY_REPAIR_OWNER,
            "before_revision": BOUNDARY_BEFORE, "after_revision": BOUNDARY_AFTER,
            "factory_capture_owners": list(CONTRACT_CAPTURE_OWNERS),
            "factory_capture_before_revision": CONTRACT_CAPTURE_BEFORE,
            "factory_capture_dependencies_revision": CONTRACT_CAPTURE_DEPENDENCIES,
            "factory_capture_after_revision": CONTRACT_CAPTURE_AFTER,
            "scope": "exact two committed whole-file factory/dependency changes, then decoder import and quoted-boundary loop inverse; original historical bytes recovered; no fresh objective execution"}


def verify_rust_signed_evolution(source, contents, historical_hash):
    require(source == RUST_SIGNED_SOURCE, f"unapproved Rust runtime source: {source}")
    require(historical_hash == RUST_SIGNED_BEFORE,
            f"Rust runtime historical boundary mismatch: {source}")
    # This is a whole-source admission, not a wildcard or blind replacement.
    # Both images are retained by the owner's actual native/generated proof;
    # any further executable or test-byte change needs its own reviewed owner.
    require(digest(contents) == RUST_SIGNED_AFTER,
            f"unreviewed Rust runtime drift: {source}")
    return {"path": source, "historical": historical_hash,
            "current": digest(contents), "owner": RUST_SIGNED_OWNER,
            "scope": "exact signed-selector source image; historical runtime results unchanged; fresh Rust readiness compatibility is separately retained"}


def verify_dart_signed_evolution(source, contents, historical_hash):
    require(source == DART_SIGNED_SOURCE, f"unapproved Dart runtime source: {source}")
    require(historical_hash == DART_SIGNED_BEFORE,
            f"Dart runtime historical boundary mismatch: {source}")
    activation = git("show", f"{DART_SIGNED_ACTIVATION}:{source}")
    require(digest(activation) == DART_SIGNED_BEFORE,
            f"Dart runtime activation boundary mismatch: {source}")
    require(digest(contents) == DART_SIGNED_AFTER,
            f"unreviewed Dart runtime drift: {source}")
    return {"path": source, "historical": historical_hash,
            "activation_commit": DART_SIGNED_ACTIVATION,
            "current": digest(contents), "owner": DART_SIGNED_OWNER,
            "scope": "exact whole Dart signed-selector source image; historical runtime results unchanged; fresh Dart compatibility is separately retained"}


def verify_rust_numeric_evolution(source, contents, historical_hash, read=None):
    require(source in RUST_NUMERIC_IMAGES, f"unapproved Rust numeric source: {source}")
    historical, activation, accepted = RUST_NUMERIC_IMAGES[source]
    require(historical_hash == historical,
            f"Rust numeric historical boundary mismatch: {source}")
    before = git("show", f"{RUST_NUMERIC_ACTIVATION}:{source}")
    require(digest(before) == activation,
            f"Rust numeric activation boundary mismatch: {source}")
    predecessors = []
    if source == RUST_SIGNED_SOURCE:
        predecessors.append(verify_rust_signed_evolution(source, before, historical_hash))
    require(digest(contents) == accepted,
            f"unreviewed Rust numeric drift: {source}")
    read = read or read_relative
    for support, expected in RUST_NUMERIC_SUPPORT.items():
        require(digest(read(support)) == expected,
                f"unreviewed Rust numeric support drift: {support}")
    return {"path": source, "historical": historical_hash,
            "activation_commit": RUST_NUMERIC_ACTIVATION, "activation": activation,
            "current": digest(contents), "owner": RUST_NUMERIC_OWNER,
            "predecessors": predecessors,
            "support_sources": dict(RUST_NUMERIC_SUPPORT),
            "scope": "exact numeric source image; original historical and signed-selector results unchanged; fresh runtime/readiness compatibility is separately retained"}


def _phase0_subtest_inverse(actual, committed, subtests, stage):
    restored = actual
    for name in subtests:
        pattern = (rb"^subtest '" + re.escape(name.encode()) +
                   rb"' => sub \{\n.*?^\};\n")
        old = re.findall(pattern, committed, re.MULTILINE | re.DOTALL)
        new = re.findall(pattern, actual, re.MULTILINE | re.DOTALL)
        require(len(old) == len(new) == 1 and old[0] != new[0],
                f'Phase0 {stage} fixture group anchor')
        restored = restored.replace(new[0], old[0], 1)
    require(restored == committed, f'Phase0 {stage} fixture inverse mismatch')
    return restored


def phase0_assertion_fixture_reader(read, images):
    """Restore the prior complete fixture beneath the guarded helper assertions."""
    actual = read(PHASE0_FIXTURE)
    require(digest(actual) == PHASE0_HOST_PREDICATE_AFTER,
            'unreviewed current Phase0 assertion fixture')
    transitions = (
        ('e66cedc37d5ad7b7ba7ecc85a068e544792ead65', 'b50bed512330c2120b9ecd3bc2900b224d1a00b2',
         '91bdd1401896e226ee11bbd99ddd30f479fe11af89f7b81991c4ebc6f95c31ee'),
        ('b50bed512330c2120b9ecd3bc2900b224d1a00b2', '5e5abc8adacfc95f79bb95b46951b1d62feb0915',
         'd1e804ac22a0edca6fced74571ecd9fdd9352bac5896e0ee69b6662a9de5b6a1'),
        ('b35a7f8c4abeebd8e8531c97d209b91667d3e413', 'e24def1b4ee0f4473548fdd1dbd7350029ff3528',
         '001a0d1915d9061e3b0126d2d7a624a7aee66af73ee0de8ba31817a2abd65d46'),
    )
    assertion_source = images.image(transitions[0][0], PHASE0_FIXTURE, PHASE0_ASSERTION_AFTER)
    current = assertion_source
    for parent, commit, fingerprint in transitions:
        require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                'Phase0 fixture successor parent mismatch')
        require(images.image(parent, PHASE0_FIXTURE, digest(current)) == current,
                'Phase0 fixture successor preimage mismatch')
        current = images.image(commit, PHASE0_FIXTURE, fingerprint)
    old_comment_diagnostic = (
        b"    is($commented_brace_ctx{last_error}{stage}, 'bootstrap_parse', "
        b"'commented closing brace rejects during bootstrap parsing');\n")
    new_comment_diagnostic = (
        b"    is_deeply(\n"
        b"        [@{$commented_brace_ctx{last_error}}{qw(stage summary)}],\n"
        b"        ['validate_dsl_syntax', 'Rule definition inside open block'],\n"
        b"        'DSL validation reports the rule introduced after the unclosed action'\n"
        b"    );\n")
    updates = (
        (old_comment_diagnostic, new_comment_diagnostic),
        (rb"like($out, qr/^1\.\.15$/m, 'all fifteen regression groups finish');",
         rb"like($out, qr/^1\.\.19$/m, 'all nineteen regression groups finish');"),
        (rb"like($out, qr/^1\.\.143$/m, 'the admitted staged-AST consumer completes its exact top-level plan');",
         rb"like($out, qr/^1\.\.145$/m, 'the admitted staged-AST consumer completes its exact top-level plan');"),
    )
    expected = current
    for before, after in updates:
        require(expected.count(before) == 1, 'Phase0 closeout assertion anchor mismatch')
        expected = expected.replace(before, after, 1)
    count_transitions = (
        ('991c87713a9999883802e9506db930dd2fc23aa7', '8273e6aca47ae3fa7a99a865f7be08edbde9826c',
         '71f71b017dd905260f3a47d7cbabdd18e677378d518319a90dd73dc5041567e3'),
        ('8273e6aca47ae3fa7a99a865f7be08edbde9826c', '9ccdf8f5ab7c759e6e94f2fa9e85688d93aacb9f',
         '21c4ce4593e9a87381f18576091e210ae221782aac4c2991d87738b4cd5a912e'),
    )
    for parent, commit, fingerprint in count_transitions:
        require(git('rev-parse', commit + '^1').strip() == parent.encode(),
                'Phase0 array count fixture successor parent mismatch')
        require(images.image(parent, PHASE0_FIXTURE, digest(expected)) == expected,
                'Phase0 array count fixture successor preimage mismatch')
        expected = images.image(commit, PHASE0_FIXTURE, fingerprint)
    predicate_preimage = images.image(PHASE0_HOST_PREDICATE_BASE, PHASE0_FIXTURE, PHASE0_HOST_PREDICATE_BEFORE)
    require(predicate_preimage == expected, 'Phase0 host-predicate fixture preimage mismatch')
    committed = images.image(PHASE0_ASSERTION_ACTIVATION, PHASE0_FIXTURE, PHASE0_RUNTIME_AFTER)
    restored = _phase0_subtest_inverse(assertion_source, committed, PHASE0_ASSERTION_SUBTESTS, 'assertion')

    def prior_stage(name):
        return restored if name == PHASE0_FIXTURE else read(name)

    return prior_stage, dict(owner=PHASE0_ASSERTION_OWNER, path=PHASE0_FIXTURE,
        prior_commit=PHASE0_ASSERTION_ACTIVATION, preserved_committed_sha256=digest(committed),
        actual_current_sha256=digest(actual), subtests=list(PHASE0_ASSERTION_SUBTESTS),
        host_predicate_preimage_commit=PHASE0_HOST_PREDICATE_BASE,
        host_predicate_preimage_sha256=PHASE0_HOST_PREDICATE_BEFORE,
        scope='Guarded Array assertions, exact multiline regex groups and host predicate expectations')


def phase0_runtime_fixture_reader(read, images):
    """Preserve the complete committed fixture before nine reviewed repairs."""
    actual = read(PHASE0_FIXTURE)
    require(digest(actual) == PHASE0_RUNTIME_AFTER,
            'unreviewed current Phase0 runtime fixture')
    committed = images.image(PHASE0_HANDLER_COMMIT, PHASE0_FIXTURE, PHASE0_HANDLER_AFTER)
    restored = _phase0_subtest_inverse(actual, committed, PHASE0_RUNTIME_SUBTESTS, 'runtime')
    def prior_stage(name):
        return restored if name == PHASE0_FIXTURE else read(name)
    return prior_stage, dict(owner='DART-STARTUP-READING.2.24.2', path=PHASE0_FIXTURE,
        prior_commit=PHASE0_HANDLER_COMMIT, preserved_committed_sha256=digest(committed),
        actual_current_sha256=digest(actual), subtests=list(PHASE0_RUNTIME_SUBTESTS),
        scope='Nine runtime/comment fixture repairs only; exact older two/twenty/six stages and all historical results retained')


def phase0_handler_fixture_reader(read, images):
    """Admit only the two reviewed handler groups before older calibrations."""
    actual = read(PHASE0_FIXTURE)
    require(digest(actual) == PHASE0_HANDLER_AFTER,
            'unreviewed current Phase0 handler fixture')
    committed = images.image(PHASE0_HANDLER_PARENT, PHASE0_FIXTURE, PHASE0_HANDLER_BEFORE)
    reviewed = images.image(PHASE0_HANDLER_COMMIT, PHASE0_FIXTURE, PHASE0_HANDLER_AFTER)
    require(actual == reviewed, 'Phase0 handler committed image mismatch')
    restored = _phase0_subtest_inverse(actual, committed, PHASE0_HANDLER_SUBTESTS, 'handler')
    def prior_stage(name):
        return restored if name == PHASE0_FIXTURE else read(name)
    return prior_stage, dict(owner=PHASE0_HANDLER_OWNER,
        admission_owner='DART-STARTUP-READING.2.24.2', path=PHASE0_FIXTURE,
        source_commit=PHASE0_HANDLER_COMMIT, prior_commit=PHASE0_HANDLER_PARENT,
        preserved_committed_sha256=digest(committed), actual_current_sha256=digest(actual),
        subtests=list(PHASE0_HANDLER_SUBTESTS),
        scope='Exact committed two-group handler fixture transition; all older inverses and historical runtime results unchanged')


def phase0_value_fixture_reader(read, images, expected_table=PHASE0_VALUE_SHA256):
    """Invert exactly twenty value-oracle assertions before all prior stages."""
    raw = read(PHASE0_VALUE_TABLE)
    require(digest(raw) == expected_table, 'unreviewed Phase0 value table')
    require(len(raw) <= 32768, 'Phase0 value table bound')
    data = _IMAGE_MODULE.strict_json(gzip.decompress(raw))
    require(isinstance(data, dict) and set(data) == {
        'schema_version', 'owner', 'path', 'activation_commit',
        'before_sha256', 'after_sha256', 'hunks'}, 'Phase0 value table schema')
    require(type(data['schema_version']) is int and data['schema_version'] == 1,
            'Phase0 value table version')
    require(data['owner'] == PHASE0_VALUE_OWNER and data['path'] == PHASE0_FIXTURE,
            'Phase0 value owner or path')
    require(data['activation_commit'] == PHASE0_VALUE_ACTIVATION and
            data['before_sha256'] == PHASE0_VALUE_BEFORE, 'Phase0 value committed boundary')
    committed = images.image(data['activation_commit'], PHASE0_FIXTURE, data['before_sha256'])
    actual = read(PHASE0_FIXTURE)
    require(digest(actual) == data['after_sha256'], 'unreviewed current Phase0 value fixture')
    hunks = data['hunks']
    require(isinstance(hunks, list) and len(hunks) == 20, 'Phase0 value hunk population')
    restored = actual
    for hunk in hunks:
        require(isinstance(hunk, dict) and set(hunk) == {'before', 'after'} and
                all(isinstance(hunk[k], str) and hunk[k] for k in hunk) and
                hunk['before'] != hunk['after'], 'Phase0 value hunk schema')
        old, new = hunk['before'].encode(), hunk['after'].encode()
        require(restored.count(new) == 1 and committed.count(old) == 1,
                'Phase0 value hunk anchor')
        restored = restored.replace(new, old, 1)
    require(restored == committed, 'Phase0 value inverse mismatch')
    def prior_stage(name):
        return restored if name == PHASE0_FIXTURE else read(name)
    return prior_stage, dict(owner=PHASE0_VALUE_OWNER, path=PHASE0_FIXTURE,
        activation_commit=data['activation_commit'], preserved_committed_sha256=digest(committed),
        actual_current_sha256=digest(actual), table_sha256=digest(raw), exact_assertion_edits=20,
        scope='Finite value/effect oracle calibration; every prior fixture/image stage remains; no historical runtime result change')


def owned_phase0_entry_fixture_stage(read=None):
    """Preserve Phase 0 before its entry-endpoint assertion updates."""
    read = read_relative if read is None else read

    class Phase0EntryFixtureStage(_IMAGE_MODULE.SourceBackedCIStage):
        SOURCES = (PHASE0_FIXTURE,)
        SUPPORT = ()

    owner = 'SEXPR-DOCUMENT-INTEGRATION.4'
    activation = '400a1f97ec8596ad7510535b56c266e835018a06'
    data = dict(version=1, owner=owner, activation_commit=activation, support=[], sources=[dict(
        path=PHASE0_FIXTURE,
        before_sha256=PHASE0_HOST_PREDICATE_AFTER,
        current_sha256='35b40a8f068af4f3559aee99eb81b0df107218ae2cc34360247651ba01c18489')])
    raw = json.dumps(data, sort_keys=True).encode()
    return Phase0EntryFixtureStage(raw, digest(raw), owner, activation, git, read)


def phase0_fixture_reader(read, images, expected_table=PHASE0_FIXTURE_SHA256):
    entry_fixture = owned_phase0_entry_fixture_stage(read)
    prior, assertion_evolution = phase0_assertion_fixture_reader(entry_fixture.read_before, images)
    prior, runtime_evolution = phase0_runtime_fixture_reader(prior, images)
    prior, handler_evolution = phase0_handler_fixture_reader(prior, images)
    prior, value_evolution = phase0_value_fixture_reader(prior, images)
    effective, previous = _prior_phase0_fixture_reader(prior, images, expected_table)
    return effective, dict(previous, value_calibration=value_evolution,
        prior_fixture_sha256=previous['actual_current_sha256'],
        actual_current_sha256=digest(entry_fixture.read(PHASE0_FIXTURE)),
        entry_endpoint_assertions=entry_fixture.report(),
        current_assertions=assertion_evolution,
        runtime_diagnostics=runtime_evolution,
        handler_compilation=handler_evolution,
        source_stage='actual current fixture; entry endpoint, earlier assertion, runtime, handler and value stages restored to committed images')


def owned_product_successor_reader(read, images):
    """Verify exact current sources before exposing the existing product images."""
    read = offline_carrier_history(read, 'rust/linkedspec-runtime/tests/inter_match_gap_capture_contract.rs')
    perl_contracts = 'perl/LinkedSpec/ActionIR/Contracts.pm'
    perl_child_keys_commit = '23b8e1b7853c05a6e388a3555b32fecc25c07325'
    perl_child_keys_parent = '58f2d999b041f621684f119aae150b35fc76d7c0'
    perl_call_base = '551f7108d2dec6bba1d132e7924838268186b4ad'
    perl_call_commit = '334bd0c858b1f91aeea6abb5f5662e89a4f59454'
    perl_call_sha256 = '0429447a5c081311daf0fc2cd89ec14f445c3224945ffde60631c7974f20d1df'
    perl_entry_span_base = '1d3855b3cf40a6c38c30416a90384e583d980279'
    perl_entry_span_sha256 = 'e4076836e26137f709d63976c18a09038318b48c593eba7238a86403040dc0f5'
    require(git('rev-parse', perl_child_keys_commit + '^1').strip() == perl_child_keys_parent.encode(),
            'Perl child-rule successor parent mismatch')
    images.image(perl_child_keys_parent, perl_contracts,
                 'fb82fe254c7cef42878044547b4f19045506f63ff547b9d1e56d46a8b25251c1')
    rust_expr = 'rust/linkedspec-core/src/expr.rs'
    rust_escape_commit = '76ce790ee6218b544747fa013a5f5b2fe7d7467b'
    rust_escape_parent = 'c882b8cac3cae1d258c683641ce85af77bde10ae'
    rust_escape_sha256 = '70756284fa44698fe17b1a5b8857fccb26b78c4bdf7a679953ff9edd0bfae831'
    previous_rust_expr = images.image('3b8e44481799069580ea1bf20b5f3305f215753b', rust_expr,
                                      'e5e889dc7e2ea1cf2814266cda625113a09d5e79932320febd0214974165aabc')
    require(git('rev-parse', rust_escape_commit + '^1').strip() == rust_escape_parent.encode(),
            'Rust quoted string successor parent mismatch')
    require(images.image(rust_escape_parent, rust_expr, digest(previous_rust_expr)) == previous_rust_expr,
            'Rust quoted string successor preimage mismatch')
    require(git('rev-parse', DIGIT_LABEL_CALL_COMMIT + '^1').strip() == DIGIT_LABEL_CALL_PARENT.encode(),
            'Rust digit-label call successor parent mismatch')
    require(images.image(DIGIT_LABEL_CALL_PARENT, rust_expr, rust_escape_sha256) ==
            images.image(rust_escape_commit, rust_expr, rust_escape_sha256),
            'Rust digit-label call successor preimage mismatch')
    reviewed = (
        ('dart/lib/src/action/action_contracts.dart', '73dcfea0d4805a2aefefb5f00cbf4cf0701fe28b',
         '1cf2ae7e71e4175d9ecb19595fe24f47c230f426379381e2f4479468579d7e9b'),
        ('dart/test/inter_match_gap_capture_contract_test.dart', '9f88514278872196677027a96f9a6b86a8a7a631',
         '049c5874f4f0feaa7a16bb46b26c61041d6565de92f57aa292400d4cb2652d57'),
        ('julia/src/runtime/Interpreter.jl', 'c2b07c41d08dc449c3e96ae3261e2d579f8148fe',
         '270f0e5dc4b5b8d66de40eff7bface7bc074779004cc973cf2d8dd605621f02a'),
        (perl_contracts, perl_child_keys_commit,
         '123b301281b4111bfa1c01d7984789454123266ff452eec5e716e2382262f2b3'),
        (rust_expr, DIGIT_LABEL_CALL_COMMIT,
         'd47e4a98bbf9962e10aaa1dfbd5068b9abf18c4f90d76e7dec259cc1be443796'),
        ('rust/linkedspec-runtime/src/engine.rs', '0cce7be20a4ab2e868154302acd4049f17003d46',
         'a56509560e177093c5181804bdee0a537050148b2bf9ce8bc3c6f398efa68682'),
        ('rust/linkedspec-runtime/src/runtime.rs', 'e7eb81e9377a5cfc7a0ea571bbb57c6d1f97c62f',
         '4b50d0823334a50aee019458bca7dbcfe018bd0a8011a60b4f11ad9633a85c1d'),
    )
    admitted = {row['path']: row for row in images.report()}
    predecessors = {}
    transitions = []
    for path, commit, fingerprint in reviewed:
        previous = admitted[path]
        prior = previous['activation_commit']
        require(git('merge-base', prior, commit).strip() == prior.encode(),
                'product successor ancestry mismatch: ' + path)
        committed = images.image(commit, path, fingerprint)
        current = read(path)
        if path == perl_contracts:
            require(git('merge-base', commit, perl_call_base).strip() == commit.encode() and
                    images.image(perl_call_base, path, fingerprint) == committed,
                    'Perl symbolic call successor preimage mismatch')
            require(git('rev-parse', perl_call_commit + '^1').strip() == perl_call_base.encode(),
                    'Perl symbolic call successor parent mismatch')
            require(git('merge-base', perl_call_commit, perl_entry_span_base).strip() == perl_call_commit.encode() and
                    images.image(perl_entry_span_base, path, perl_call_sha256) ==
                    images.image(perl_call_commit, path, perl_call_sha256),
                    'Perl entry span successor preimage mismatch')
            admitted_current = digest(current) == perl_entry_span_sha256
        else:
            admitted_current = current == committed
        require(admitted_current, 'unreviewed current product successor: ' + path)
        predecessors[path] = images.image(prior, path, previous['current_sha256'])
        transitions.append(dict(path=path, source_commit=commit, prior_commit=prior,
            actual_current_sha256=digest(current), prior_sha256=previous['current_sha256']))
        if path == perl_contracts:
            transitions[-1].update(reviewed_transition_base=perl_call_base, committed_successor_sha256=fingerprint,
                                   entry_span_transition_base=perl_entry_span_base,
                                   entry_span_preimage_sha256=perl_call_sha256)
        if path == rust_expr:
            transitions[-1].update(reviewed_transition_base=DIGIT_LABEL_CALL_PARENT,
                                   committed_successor_sha256=rust_escape_sha256)
    def preceding(path):
        return predecessors[path] if path in predecessors else read(path)
    return preceding, transitions


def falsify_product_successors(read, images, transitions):
    rejected = []
    for row in transitions:
        source = row['path']
        previous = images.image(row['prior_commit'], source, row['prior_sha256'])
        controls = [('source-appended', read(source) + b'\n# unreviewed\n'),
                    ('prior-stage', previous)]
        if 'reviewed_transition_base' in row:
            preimage = images.image(row['reviewed_transition_base'], source, row['committed_successor_sha256'])
            controls.append(('transition-preimage', preimage))
        if 'entry_span_transition_base' in row:
            preimage = images.image(row['entry_span_transition_base'], source, row['entry_span_preimage_sha256'])
            controls.append(('entry-span-preimage', preimage))
        for label, candidate in controls:
            def corrupt(path):
                return candidate if source == path else read(path)
            try:
                owned_product_successor_reader(corrupt, images)
            except ValueError as error:
                require(str(error) == 'unreviewed current product successor: ' + source,
                        'unrelated product successor rejection: ' + label)
                rejected.append((source, label))
            else:
                raise ValueError('product successor corruption admitted: ' + source)
    return rejected


def _prior_phase0_fixture_reader(read, images, expected_table=PHASE0_FIXTURE_SHA256):
    """Restore only the owned six-assertion fixture edit, before image admission.

    The returned view is an explicit committed activation stage. Actual current
    bytes and table are observed first and have separate reported provenance.
    """
    raw = read(PHASE0_FIXTURE_TABLE)
    require(digest(raw) == expected_table, 'unreviewed Phase0 fixture table')
    require(len(raw) <= 32768, 'Phase0 fixture table bound')
    data = _IMAGE_MODULE.strict_json(gzip.decompress(raw))
    require(isinstance(data, dict) and set(data) == {
        'schema_version', 'owner', 'path', 'activation_commit',
        'before_sha256', 'after_sha256', 'hunks'}, 'Phase0 fixture table schema')
    require(type(data['schema_version']) is int and data['schema_version'] == 1,
            'Phase0 fixture table version')
    require(data['owner'] == PHASE0_FIXTURE_OWNER and data['path'] == PHASE0_FIXTURE,
            'Phase0 fixture owner or path')
    row = images.rows[PHASE0_FIXTURE]
    require(data['activation_commit'] == images.data['activation_commit'] and
            data['before_sha256'] == row['current_sha256'], 'Phase0 fixture committed boundary')
    committed = images.image(data['activation_commit'], PHASE0_FIXTURE, data['before_sha256'])
    actual = read(PHASE0_FIXTURE)
    require(digest(actual) == data['after_sha256'], 'unreviewed current Phase0 fixture')
    hunks = data['hunks']
    require(isinstance(hunks, list) and len(hunks) == 6, 'Phase0 fixture hunk population')
    restored = actual
    for hunk in hunks:
        require(isinstance(hunk, dict) and set(hunk) == {'before', 'after'} and
                all(isinstance(hunk[k], str) and hunk[k] for k in hunk) and
                hunk['before'] != hunk['after'], 'Phase0 fixture hunk schema')
        old, new = hunk['before'].encode(), hunk['after'].encode()
        require(restored.count(new) == 1 and committed.count(old) == 1,
                'Phase0 fixture hunk anchor')
        restored = restored.replace(new, old, 1)
    require(restored == committed, 'Phase0 fixture inverse mismatch')
    def committed_stage(name):
        return restored if name == PHASE0_FIXTURE else read(name)
    return committed_stage, dict(owner=PHASE0_FIXTURE_OWNER, path=PHASE0_FIXTURE,
        activation_commit=data['activation_commit'], preserved_committed_sha256=digest(committed),
        actual_current_sha256=digest(actual), table_sha256=digest(raw), exact_assertion_edits=6,
        source_stage='actual current fixture; exact inverse precedes preserved committed image admission',
        scope='Fixture calibration only; historical runtime results unchanged; no fresh objective admission')


def falsify_phase0_fixture(images):
    prior, _ = phase0_assertion_fixture_reader(owned_phase0_entry_fixture_stage().read_before, images)
    prior, _ = phase0_runtime_fixture_reader(prior, images)
    prior, _ = phase0_handler_fixture_reader(prior, images)
    read, _ = phase0_value_fixture_reader(prior, images)
    raw = read(PHASE0_FIXTURE_TABLE)
    data = _IMAGE_MODULE.strict_json(gzip.decompress(raw))
    rejected = []
    def reject(label, reader, expected, table_sha=PHASE0_FIXTURE_SHA256):
        try:
            _prior_phase0_fixture_reader(reader, images, table_sha)
        except ValueError as error:
            require(str(error) == expected, 'unrelated Phase0 fixture rejection: ' + label)
            rejected.append(label)
        else:
            raise ValueError('Phase0 fixture corruption admitted: ' + label)
    for label, value in (('source-appended', read(PHASE0_FIXTURE) + b'# unreviewed\n'),
                         ('source-missing', b''),
                         ('prior-committed-stage', images.image(data['activation_commit'],
                            PHASE0_FIXTURE, data['before_sha256']))):
        reject(label, lambda name: value if name == PHASE0_FIXTURE else read(name),
               'unreviewed current Phase0 fixture')
    reject('table-bytes', lambda name: raw + b' ' if name == PHASE0_FIXTURE_TABLE else read(name),
           'unreviewed Phase0 fixture table')
    for label, field, value, expected in (
            ('owner', 'owner', 'TYPE-REFERENCE-BOOK.1.2.20.1.11', 'Phase0 fixture owner or path'),
            ('path', 'path', '../outside', 'Phase0 fixture owner or path'),
            ('revision', 'activation_commit', '0' * 40, 'Phase0 fixture committed boundary'),
            ('before-hash', 'before_sha256', '0' * 64, 'Phase0 fixture committed boundary'),
            ('after-hash', 'after_sha256', '0' * 64, 'unreviewed current Phase0 fixture'),
            ('hunk-omission', 'hunks', data['hunks'][:-1], 'Phase0 fixture hunk population')):
        changed = dict(data)
        changed[field] = value
        candidate = gzip.compress(json.dumps(changed, sort_keys=True).encode(), mtime=0)
        reject(label, lambda name: candidate if name == PHASE0_FIXTURE_TABLE else read(name),
               expected, digest(candidate))
    changed = json.loads(json.dumps(data))
    changed['hunks'][0]['before'] += '# unreviewed'
    candidate = gzip.compress(json.dumps(changed, sort_keys=True).encode(), mtime=0)
    reject('hunk-rebinding', lambda name: candidate if name == PHASE0_FIXTURE_TABLE else read(name),
           'Phase0 fixture hunk anchor', digest(candidate))
    return rejected


def falsify_phase0_value_fixture(images):
    prior, _ = phase0_assertion_fixture_reader(owned_phase0_entry_fixture_stage().read_before, images)
    prior, _ = phase0_runtime_fixture_reader(prior, images)
    prior, _ = phase0_handler_fixture_reader(prior, images)
    raw = prior(PHASE0_VALUE_TABLE)
    data = _IMAGE_MODULE.strict_json(gzip.decompress(raw))
    rejected = []
    def reject(label, reader, expected, table_sha=PHASE0_VALUE_SHA256):
        try:
            phase0_value_fixture_reader(reader, images, table_sha)
        except ValueError as error:
            require(str(error) == expected, 'unrelated Phase0 value rejection: ' + label)
            rejected.append(label)
        else:
            raise ValueError('Phase0 value corruption admitted: ' + label)
    for label, value in (('source-appended', prior(PHASE0_FIXTURE) + b'# unreviewed\n'),
                         ('source-missing', b''),
                         ('prior-committed-stage', images.image(PHASE0_VALUE_ACTIVATION,
                            PHASE0_FIXTURE, PHASE0_VALUE_BEFORE))):
        reject(label, lambda name: value if name == PHASE0_FIXTURE else prior(name),
               'unreviewed current Phase0 value fixture')
    reject('table-bytes', lambda name: raw + b' ' if name == PHASE0_VALUE_TABLE else prior(name),
           'unreviewed Phase0 value table')
    for label, field, value, expected in (
            ('owner', 'owner', PHASE0_FIXTURE_OWNER, 'Phase0 value owner or path'),
            ('path', 'path', '../outside', 'Phase0 value owner or path'),
            ('revision', 'activation_commit', '0' * 40, 'Phase0 value committed boundary'),
            ('before-hash', 'before_sha256', '0' * 64, 'Phase0 value committed boundary'),
            ('after-hash', 'after_sha256', '0' * 64, 'unreviewed current Phase0 value fixture'),
            ('hunk-omission', 'hunks', data['hunks'][:-1], 'Phase0 value hunk population')):
        changed = dict(data); changed[field] = value
        candidate = gzip.compress(json.dumps(changed, sort_keys=True).encode(), mtime=0)
        reject(label, lambda name: candidate if name == PHASE0_VALUE_TABLE else prior(name),
               expected, digest(candidate))
    for label, change in (('hunk-rebinding', lambda rows: rows[0].update(before=rows[0]['before'] + '# unreviewed')),
                          ('hunk-duplicate', lambda rows: rows.__setitem__(1, dict(rows[0])))):
        changed = json.loads(json.dumps(data)); change(changed['hunks'])
        candidate = gzip.compress(json.dumps(changed, sort_keys=True).encode(), mtime=0)
        reject(label, lambda name: candidate if name == PHASE0_VALUE_TABLE else prior(name),
               'Phase0 value hunk anchor', digest(candidate))
    return rejected


def falsify_phase0_handler_fixture(images):
    prior, _ = phase0_assertion_fixture_reader(owned_phase0_entry_fixture_stage().read_before, images)
    read, _ = phase0_runtime_fixture_reader(prior, images)
    actual = read(PHASE0_FIXTURE)
    committed = images.image(PHASE0_HANDLER_PARENT, PHASE0_FIXTURE, PHASE0_HANDLER_BEFORE)
    rejected = []
    for label, value in (
            ('source-appended', actual + b'# unreviewed\n'),
            ('source-missing', b''),
            ('prior-committed-stage', committed),
            ('source-group-edit', actual.replace(b'constructor exposes', b'constructor hides', 1))):
        require(value != actual, 'ineffective handler fixture corruption: ' + label)
        try:
            phase0_handler_fixture_reader(
                lambda name: value if name == PHASE0_FIXTURE else read(name), images)
        except ValueError as error:
            require(str(error) == 'unreviewed current Phase0 handler fixture',
                    'unrelated handler fixture rejection: ' + label)
            rejected.append(label)
        else:
            raise ValueError('handler fixture corruption admitted: ' + label)
    anchor = ("subtest '" + PHASE0_HANDLER_SUBTESTS[0] + "' => sub {\n").encode()
    for label, value, expected in (
            ('inverse-outside-group', actual + b'# unreviewed\n', 'Phase0 handler fixture inverse mismatch'),
            ('inverse-missing-anchor', actual.replace(anchor, b'', 1), 'Phase0 handler fixture group anchor'),
            ('inverse-duplicate-anchor', actual + anchor + b'};\n', 'Phase0 handler fixture group anchor'),
            ('inverse-unchanged-groups', committed, 'Phase0 handler fixture group anchor')):
        try:
            _phase0_subtest_inverse(value, committed, PHASE0_HANDLER_SUBTESTS, 'handler')
        except ValueError as error:
            require(str(error) == expected, 'unrelated handler inverse rejection: ' + label)
            rejected.append(label)
        else:
            raise ValueError('handler fixture inverse corruption admitted: ' + label)
    return rejected


def falsify_phase0_runtime_fixture(images):
    prior, _ = phase0_assertion_fixture_reader(owned_phase0_entry_fixture_stage().read_before, images)
    actual = prior(PHASE0_FIXTURE)
    committed = images.image(PHASE0_HANDLER_COMMIT, PHASE0_FIXTURE, PHASE0_HANDLER_AFTER)
    rejected = []
    for label, value in (
            ('source-appended', actual + b'# unreviewed\n'),
            ('source-missing', b''),
            ('prior-committed-stage', committed),
            ('runtime-assertion', actual.replace(b'forced get_parser runtime parser failure still propagates',
                                                b'forced get_parser runtime parser failure never propagates', 1)),
            ('comment-control', actual.replace(b'closing brace inside a line comment does not close',
                                              b'closing brace inside a line comment closes', 1)),
            ('unrelated-group', actual.replace(b'Discovered target specs for regression pass',
                                              b'Discovered target specs omitted', 1))):
        require(value != actual, 'ineffective runtime fixture corruption: ' + label)
        try:
            phase0_runtime_fixture_reader(
                lambda name: value if name == PHASE0_FIXTURE else prior(name), images)
        except ValueError as error:
            require(str(error) == 'unreviewed current Phase0 runtime fixture',
                    'unrelated runtime fixture rejection: ' + label)
            rejected.append(label)
        else:
            raise ValueError('runtime fixture corruption admitted: ' + label)
    anchor = ("subtest '" + PHASE0_RUNTIME_SUBTESTS[0] + "' => sub {\n").encode()
    for label, value, expected in (
            ('inverse-outside-group', actual + b'# unreviewed\n', 'Phase0 runtime fixture inverse mismatch'),
            ('inverse-missing-anchor', actual.replace(anchor, b'', 1), 'Phase0 runtime fixture group anchor'),
            ('inverse-duplicate-anchor', actual + anchor + b'};\n', 'Phase0 runtime fixture group anchor'),
            ('inverse-unchanged-groups', committed, 'Phase0 runtime fixture group anchor')):
        try:
            _phase0_subtest_inverse(value, committed, PHASE0_RUNTIME_SUBTESTS, 'runtime')
        except ValueError as error:
            require(str(error) == expected, 'unrelated runtime inverse rejection: ' + label)
            rejected.append(label)
        else:
            raise ValueError('runtime fixture inverse corruption admitted: ' + label)
    return rejected


def falsify_phase0_assertion_fixture(images):
    read = owned_phase0_entry_fixture_stage().read_before
    prior, _ = phase0_assertion_fixture_reader(read, images)
    actual = read(PHASE0_FIXTURE)
    predicate_preimage = images.image(PHASE0_HOST_PREDICATE_BASE, PHASE0_FIXTURE, PHASE0_HOST_PREDICATE_BEFORE)
    rejected = []
    for label, value in (('source-appended', actual + b'# unreviewed\n'),
                         ('source-missing', b''),
                         ('pre-host-predicate-stage', predicate_preimage),
                         ('prior-committed-stage', prior(PHASE0_FIXTURE))):
        try:
            phase0_assertion_fixture_reader(
                lambda name: value if name == PHASE0_FIXTURE else read(name), images)
        except ValueError as error:
            require(str(error) == 'unreviewed current Phase0 assertion fixture',
                    'unrelated Phase0 assertion fixture rejection: ' + label)
            rejected.append(label)
        else:
            raise ValueError('Phase0 assertion fixture corruption admitted: ' + label)
    return rejected


def audit_evidence(read=read_relative):
    factory = owned_factory_source_stage(read)
    read = factory.read_before
    checkpoints, sources, logs, milestones = {}, {}, {}, {}
    references = 0

    def checkpoint(path, expected=None):
        contents = read(path)
        if expected is not None:
            require(digest(contents) == expected, f"checkpoint digest mismatch: {path}")
        commit = producing_commit(path)
        require(git("show", f"{commit}:{path}") == contents,
                f"checkpoint changed since production: {path}")
        record = json.loads(contents)
        require(record["owner"] + "-verification.json" == Path(path).name,
                f"checkpoint owner mismatch: {path}")
        checkpoints[path] = {"sha256": digest(contents), "producing_commit": commit}
        return record, commit

    for suffix in MILESTONES:
        path = f"docs/checkpoints/{PREFIX}{suffix}-verification.json"
        record, milestone_commit = checkpoint(path)
        milestones[suffix] = record
        if "audit" in record:
            audit = record["audit"]
            children = [(p, row["sha256"]) for p, row in audit["checkpoints"].items()]
            comparisons = []
            for child_path, expected in children:
                child, child_commit = checkpoint(child_path, expected)
                for source, source_hash in child["source_hashes"].items():
                    comparisons.append((source, source_hash, child_commit))
            current_hashes = audit["current_source_hashes"]
            log_hashes = audit["log_hashes"]
        else:
            for row in record["checkpoint_hashes"]:
                checkpoint(row["path"], row["sha256"])
            comparisons = [(row["path"], row["recorded"],
                            checkpoints[row["checkpoint"]]["producing_commit"])
                           for row in record["source_hash_comparisons"]]
            current_hashes = {row["path"]: row["current"]
                              for row in record["source_hash_comparisons"]}
            log_hashes = {row["path"]: row.get("sha256", row.get("recorded"))
                          for row in record["log_hashes"]}
        for source, expected, commit in comparisons:
            require(digest(git("show", f"{commit}:{source}")) == expected,
                    f"historical source mismatch: {source} at {commit}")
            references += 1
        for source, expected in current_hashes.items():
            require(digest(git("show", f"{milestone_commit}:{source}")) == expected,
                    f"milestone source mismatch: {source}")
            sources[source] = {"sha256": expected, "milestone": suffix}
        for log, expected in log_hashes.items():
            require(digest(read(log)) == expected, f"retained log mismatch: {log}")
            if log in logs:
                require(logs[log] == expected, f"conflicting log digest: {log}")
            logs[log] = expected

    images = current_image_admissions(read)
    action = owned_dart_action_source_stage(read, images)
    storage = owned_dart_storage_source_stage(action.read_before, images)
    observation = owned_rust_observation_source_stage(storage.read_before, images)
    progressive = owned_progressive_source_stage(observation.read_before, images)
    fixture_read, fixture_evolution = phase0_fixture_reader(progressive.read_before, images)
    fixture_read, product_successors = owned_product_successor_reader(fixture_read, images)
    source_image_evolutions = images.verify(sources, fixture_read)
    storage_read, storage_support_evolution = perl_storage_support_reader(read, images)
    numeric_read, numeric_support_evolution = numeric_support_reader(read, images)
    for evolution in source_image_evolutions:
        if evolution['path'] == PHASE0_FIXTURE:
            evolution['source_stage'] = 'preserved committed activation image before owner21 fixture calibration'
    documentation_updates, governance_updates, runtime_source_updates = [], [], []
    for source, row in sources.items():
        observed = fixture_read(source)
        admitted = images.predecessor(source, observed)
        current = digest(admitted)
        if current != row["sha256"]:
            if source == DART_SIGNED_SOURCE:
                runtime_source_updates.append(verify_dart_signed_evolution(
                    source, admitted, row["sha256"]))
                continue
            if source in RUST_NUMERIC_IMAGES:
                runtime_source_updates.append(verify_rust_numeric_evolution(
                    source, admitted, row["sha256"], read=numeric_read))
                continue
            if source == RUST_SIGNED_SOURCE:
                runtime_source_updates.append(verify_rust_signed_evolution(
                    source, admitted, row["sha256"]))
                continue
            if source == "tools/run_ci_local.sh":
                governance_updates.append(verify_governance_evolution(
                    source, admitted, row["sha256"]))
                continue
            if source == "tools/test_perl_project_data_storage.sh":
                governance_updates.append(verify_perl_storage_evolution(
                    source, admitted, row["sha256"], read=storage_read))
                continue
            if source == "t/phase0_regression.t":
                governance_updates.append(verify_signature_regression_evolution(
                    source, admitted, row["sha256"]))
                continue
            if source == "perl/LinkedSpec/ActionIR/Contracts.pm":
                governance_updates.append(verify_boundary_contract_evolution(
                    source, admitted, row["sha256"]))
                continue
            if source == "tools/check_public_aggregate_selector_surface.py":
                governance_updates.append(verify_selector_governance_evolution(
                    source, admitted, row["sha256"]))
                continue
            require(source.startswith("docs/") and source.endswith(".md"),
                    f"current executable evidence drift: {source}")
            documentation_updates.append({"path": source, "historical": row["sha256"],
                                          "current": current, "milestone": row["milestone"]})

    for update in governance_updates + runtime_source_updates:
        if update['path'] in images.rows:
            update['source_stage'] = 'preserved admitted predecessor; current image reported separately'

    # Read the original independent oracle, rather than deriving expected case
    # counts or coordinates from a runtime checker or this summary's prose.
    corpora = {}
    for stem in ("nested-tree", "context-names", "lossless-segments", "lossless-child"):
        path = f"tests/language-readiness/{stem}/cases.json"
        cases = json.loads(read(path))
        accepts, rejects = cases["accept"], cases.get("reject", [])
        names = [row if isinstance(row, str) else row.get("id", row["input"])
                 for row in accepts + rejects]
        require(len(names) == len(set(names)), f"duplicate authored case: {stem}")
        spans = 0

        def walk(value, text):
            nonlocal spans
            if isinstance(value, list):
                for child in value:
                    walk(child, text)
            elif isinstance(value, dict):
                if "span" in value:
                    span = value["span"]
                    first, last = span if isinstance(span, list) else (span["start"], span["end"])
                    require(type(first) is int and type(last) is int and
                            0 <= first <= last <= len(text), f"invalid scalar span: {stem}")
                    if "text" in value:
                        require(text[first:last] == value["text"], f"wrong scalar slice: {stem}")
                    spans += 1
                for key, child in value.items():
                    if key != "span":
                        walk(child, text)

        for case in accepts:
            walk(case["expected"], case["input"])
            if stem == "lossless-segments":
                cursor = 0
                for segment in case["expected"]:
                    span = segment["span"]
                    first, last = span if isinstance(span, list) else (span["start"], span["end"])
                    require(first == cursor, "lossless segments are not adjacent")
                    cursor = last
                require(cursor == len(case["input"]), "lossless segments omit input")
        corpora[stem] = {"accept": len(accepts), "reject": len(rejects),
                         "authored_spans": spans, "case_names": names,
                         "sha256": digest(read(path))}

    matrices = {}
    for suffix, key in (("1.2.3", "routes"), ("2.7", "typed_routes"), ("3.5", "carrier_pairs")):
        rows = {("puc" if name == "puc_lua" else name): row
                for name, row in milestones[suffix][key].items()}
        require(set(rows) == set(RUNTIMES), f"runtime membership mismatch: {suffix}")
        for row in rows.values():
            routes = row.get("routes", row.get("matched"))
            require(0 < row["retained"] <= routes, f"invalid retained routes: {suffix}")
            if suffix != "3.5":
                rejected = corpora["nested-tree" if suffix == "1.2.3" else "context-names"]["reject"]
                require(row["recoveries"] == row["retained"] * 2 * rejected,
                        f"recovery inflation: {suffix}")
            else:
                require(row["per_call"] == routes - row["retained"], "per-call pair mismatch")
        matrices[suffix] = rows

    return {"checkpoints": checkpoints, "historical_source_references": references,
            "latest_source_inputs": sources, "retained_log_hashes": logs,
            "documentation_updates": documentation_updates,
            "governance_updates": governance_updates, "corpora": corpora,
            "runtime_source_updates": runtime_source_updates,
            "source_image_evolutions": source_image_evolutions,
            "committed_product_successors": product_successors,
            "storage_support_evolution": storage_support_evolution,
            "numeric_support_evolution": numeric_support_evolution,
            "progressive_source_evolution": progressive.report(),
            "dart_action_source_evolution": action.report(),
            "dart_storage_source_evolution": storage.report(),
            "rust_observation_source_evolution": observation.report(),
            "factory_source_evolution": factory.report(),
            "constructor_admission_source_evolution": factory.constructor_admission.report(),
            "staged_diagnostic_admission_source_evolution": factory.constructor_admission.staged_diagnostic_admission.report(),
            "dart_runtime_successor_evolution": factory.runtime_successor.report(),
            "post_constructor_runtime_evolution": factory.runtime_successor.current_successor.report(),
            "matching_runtime_successor_evolution": factory.matching_successor.report(),
            "staged_diagnostic_source_evolution": factory.diagnostic_sources.report(),
            "fixture_source_evolutions": [fixture_evolution],
            "matrices": matrices,
            "limits": "Evidence integrity and independent scalar slicing; runtime execution is historical per-leaf proof. No new capability or objective promotion."}


def falsify(report):
    targets = (next(iter(report["checkpoints"])), next(iter(report["latest_source_inputs"])),
               next(iter(report["retained_log_hashes"])),
               "tests/language-readiness/context-names/cases.json")
    for target in targets:
        def corrupt(path):
            data = read_relative(path)
            return data + b" " if path == target else data
        try:
            audit_evidence(corrupt)
        except ValueError:
            continue
        raise ValueError(f"corruption control did not reject: {target}")
    for target in ("../outside", "/outside"):
        try:
            read_relative(target)
        except ValueError:
            continue
        raise ValueError(f"outside-path control did not reject: {target}")
    factory = owned_factory_source_stage(read_relative)
    images = current_image_admissions(factory.read_before)
    action = owned_dart_action_source_stage(factory.read_before, images)
    storage = owned_dart_storage_source_stage(action.read_before, images)
    observation = owned_rust_observation_source_stage(storage.read_before, images)
    progressive = owned_progressive_source_stage(observation.read_before, images)
    successor_read, _ = phase0_fixture_reader(progressive.read_before, images)
    fixture_read, transitions = owned_product_successor_reader(successor_read, images)
    images.verify(report['latest_source_inputs'], fixture_read)
    def evolution_source(path):
        return images.read_predecessor(path, fixture_read)
    ram_controls = []
    current_ci = owned_dart_ci_stage(factory.read_before)
    task_indexes = task_index_ci_stage(current_ci.read_before)
    declarations = declaration_ci_stage(task_indexes.read_before)
    monitor = monitor_ci_stage(declarations.read_before)
    policy = artifact_ci_stage(monitor.read_before)
    task_current = current_ci.restore('tools/run_ci_local.sh', evolution_source('tools/run_ci_local.sh'))
    task_predecessor = task_indexes.restore('tools/run_ci_local.sh', task_current)
    monitor_source = monitor.restore('tools/run_ci_local.sh', task_predecessor)
    ram_source = policy.restore('tools/run_ci_local.sh', monitor_source)
    inverse = ram_ci_inverse(policy.read_before, legacy=True)
    for name, candidate in (('source-appended', ram_source + b'# unreviewed\n'),
                            ('source-missing', b''), ('source-prior-stage', inverse.before)):
        try:
            inverse.restore(candidate)
        except ValueError as error:
            require(str(error) == 'unreviewed RAM CI source', 'unrelated RAM CI source rejection')
            ram_controls.append(name)
        else:
            raise ValueError('RAM CI source control did not reject')
    for name in (RAM_CI_TABLE,) + RAM_CI_SUPPORT:
        def corrupt_ram(path):
            raw = policy.read_before(path)
            return raw + b' ' if path == name else raw
        try:
            ram_ci_inverse(corrupt_ram, legacy=True)
        except ValueError as error:
            expected = 'unreviewed RAM CI table' if name == RAM_CI_TABLE else 'unreviewed RAM CI support: ' + name
            require(str(error) == expected, 'unrelated RAM CI input rejection')
            ram_controls.append(name)
        else:
            raise ValueError('RAM CI input control did not reject')
    policy_controls = []
    for name, candidate in (('source-appended', monitor_source + b'# unreviewed\n'),
                            ('source-missing', b''),
                            ('source-prior-stage', policy.before['tools/run_ci_local.sh'])):
        try:
            policy.restore('tools/run_ci_local.sh', candidate)
        except ValueError as error:
            require(str(error) == 'unreviewed artifact CI source: tools/run_ci_local.sh',
                    'unrelated artifact CI source rejection')
            policy_controls.append(name)
        else:
            raise ValueError('artifact CI source control did not reject')
    for name in (ARTIFACT_CI_TABLE,) + policy.SOURCES + policy.SUPPORT:
        def corrupt_policy(path):
            raw = monitor.read_before(path)
            return raw + b' ' if path == name else raw
        try:
            artifact_ci_stage(corrupt_policy)
        except ValueError as error:
            expected = ('unreviewed artifact CI admission' if name == ARTIFACT_CI_TABLE else
                        ('unreviewed artifact CI source: ' if name in policy.SOURCES else
                         'unreviewed artifact CI support: ') + name)
            require(str(error) == expected, 'unrelated artifact CI input rejection')
            policy_controls.append(name)
        else:
            raise ValueError('artifact CI input control did not reject')
    monitor_controls = []
    for name, candidate in (('source-appended', task_predecessor + b'# unreviewed\n'),
                            ('source-missing', b''),
                            ('source-prior-stage', monitor.before['tools/run_ci_local.sh'])):
        try:
            monitor.restore('tools/run_ci_local.sh', candidate)
        except ValueError as error:
            require(str(error) == 'unreviewed artifact CI source: tools/run_ci_local.sh',
                    'unrelated monitor CI source rejection')
            monitor_controls.append(name)
        else:
            raise ValueError('monitor CI source control did not reject')
    for name in (MONITOR_CI_TABLE,) + monitor.SOURCES + monitor.SUPPORT:
        def corrupt_monitor(path):
            raw = declarations.read_before(path)
            return raw + b' ' if path == name else raw
        try:
            monitor_ci_stage(corrupt_monitor)
        except ValueError as error:
            expected = ('unreviewed artifact CI admission' if name == MONITOR_CI_TABLE else
                        ('unreviewed artifact CI source: ' if name in monitor.SOURCES else
                         'unreviewed artifact CI support: ') + name)
            require(str(error) == expected, 'unrelated monitor CI input rejection')
            monitor_controls.append(name)
        else:
            raise ValueError('monitor CI input control did not reject')
    declaration_controls = []
    changed = 'tools/check_generated_artifacts.py'
    current = read_relative(changed)
    require(current != declarations.before[changed], 'declaration source-stage control is ineffective')
    for name, candidate in (('source-appended', current + b'# unreviewed\n'),
                            ('source-missing', b''),
                            ('source-prior-stage', declarations.before[changed])):
        try:
            declarations.restore(changed, candidate)
        except ValueError as error:
            require(str(error) == 'unreviewed artifact CI source: ' + changed,
                    'unrelated declaration source rejection')
            declaration_controls.append(name)
        else:
            raise ValueError('declaration source control did not reject')
    for name in (DECLARATION_CI_TABLE,) + declarations.SOURCES + declarations.SUPPORT:
        def corrupt_declaration(path):
            raw = task_indexes.read_before(path)
            return raw + b' ' if path == name else raw
        try:
            declaration_ci_stage(corrupt_declaration)
        except ValueError as error:
            expected = ('unreviewed artifact CI admission' if name == DECLARATION_CI_TABLE else
                        ('unreviewed artifact CI source: ' if name in declarations.SOURCES else
                         'unreviewed artifact CI support: ') + name)
            require(str(error) == expected, 'unrelated declaration input rejection')
            declaration_controls.append(name)
        else:
            raise ValueError('declaration input control did not reject')
    task_index_controls = []
    changed = 'tools/run_ci_local.sh'
    current = current_ci.read_before(changed)
    require(current != task_indexes.before[changed], 'task-index source-stage control is ineffective')
    for name, candidate in (('source-appended', current + b'# unreviewed\n'), ('source-missing', b''),
                            ('source-prior-stage', task_indexes.before[changed])):
        try:
            task_indexes.restore(changed, candidate)
        except ValueError as error:
            require(str(error) == 'unreviewed artifact CI source: ' + changed, 'unrelated task-index source rejection')
            task_index_controls.append(name)
        else:
            raise ValueError('task-index source control did not reject')
    for name in (TASK_INDEX_CI_TABLE,) + task_indexes.SOURCES + task_indexes.SUPPORT:
        def corrupt_task_index(path):
            raw = current_ci.read_before(path)
            return raw + b' ' if path == name else raw
        try:
            task_index_ci_stage(corrupt_task_index)
        except ValueError as error:
            expected = ('unreviewed artifact CI admission' if name == TASK_INDEX_CI_TABLE else
                        ('unreviewed artifact CI source: ' if name in task_indexes.SOURCES else
                         'unreviewed artifact CI support: ') + name)
            require(str(error) == expected, 'unrelated task-index input rejection')
            task_index_controls.append(name)
        else:
            raise ValueError('task-index input control did not reject')
    governance_controls = 0
    controls_by_source = {}
    storage_controls = []
    storage_row = next(row for row in report['governance_updates']
                       if row['path'] == 'tools/test_perl_project_data_storage.sh')
    storage_source = storage_row['path']
    storage_current = evolution_source(storage_source)
    storage_read, _ = perl_storage_support_reader(factory.read_before, images)
    for label, candidate in (
            ('source-appended', storage_current + b'# unreviewed\n'),
            ('source-missing', b''), ('source-duplicated', storage_current * 2),
            ('prior-stage', restore_perl_storage_inventory(storage_source, storage_current, read=storage_read))):
        try:
            verify_perl_storage_evolution(storage_source, candidate, storage_row['historical'],
                                          read=storage_read)
        except ValueError as error:
            require(str(error) == 'unreviewed Perl storage inventory source',
                    'unrelated storage source rejection')
            storage_controls.append(label)
        else:
            raise ValueError('storage source corruption control did not reject')
    for name in (STORAGE_INVENTORY_TABLE, 'tools/check_project_storage_inventory.pl',
                 'doctrine/project_data_storage/perl_temporary_owners.json'):
        def corrupt_storage(path):
            raw = storage_read(path)
            return raw + b' ' if path == name else raw
        try:
            verify_perl_storage_evolution(storage_source, storage_current, storage_row['historical'],
                                          read=corrupt_storage)
        except ValueError as error:
            expected = ('unreviewed Perl storage inventory table' if name == STORAGE_INVENTORY_TABLE
                        else 'unreviewed Perl storage inventory support: ' + name)
            require(str(error) == expected, 'unrelated storage input rejection')
            storage_controls.append(name)
        else:
            raise ValueError('storage input corruption control did not reject')
    for row in report["governance_updates"]:
        source = row["path"]
        current = evolution_source(source)
        if source == "tools/run_ci_local.sh":
            # Run every earlier CI falsifier at its original committed stage.
            current = ram_ci_inverse().restore(current)
            altered = (
                current + b"# unreviewed edit\n",
                current.replace(CI_INSERTIONS[0][1], b"", 1),
                current.replace(b"bash tools/run_python_project_data.sh tools/check_scalar_numeric_contract.py\n", b"", 1),
                current.replace(b"require_tracked_file capability_conformance/composed_objective_contract.json\n",
                                b"", 1),
                current.replace(COMPOSED_CI_INSERTIONS[1][1], b"", 1),
                current.replace(COMPOSED_CI_INSERTIONS[1][1],
                                COMPOSED_CI_INSERTIONS[1][1] * 2, 1),
                current.replace(PUSH_CI_INSERTIONS[0][1], b"", 1),
                current.replace(PUSH_CI_INSERTIONS[1][1], b"", 1),
                current.replace(PUSH_CI_INSERTIONS[1][1], PUSH_CI_INSERTIONS[1][1] * 2, 1),
                current.replace(NORMALIZATION_CI_INSERTIONS[0][1], b"", 1),
                current.replace(NORMALIZATION_CI_INSERTIONS[1][1], b"", 1),
                current.replace(NORMALIZATION_CI_INSERTIONS[1][1],
                                NORMALIZATION_CI_INSERTIONS[1][1] * 2, 1),
                current.replace(ARTIFACT_CI_INSERTIONS[0][1], b"", 1),
                current.replace(ARTIFACT_CI_INSERTIONS[1][1], b"", 1),
                current.replace(ARTIFACT_CI_INSERTIONS[1][1],
                                ARTIFACT_CI_INSERTIONS[1][1] * 2, 1),
                current.replace(RAW_READINESS_CI_INSERTIONS[0][1], b"", 1),
                current.replace(RAW_READINESS_CI_INSERTIONS[1][1], b"", 1),
                current.replace(RAW_READINESS_CI_INSERTIONS[2][1], b"", 1),
                current.replace(RAW_READINESS_CI_INSERTIONS[2][1],
                                RAW_READINESS_CI_INSERTIONS[2][1] * 2, 1),
                current.replace(RAW_READINESS_CI_INSERTIONS[2][1],
                                RAW_READINESS_CI_INSERTIONS[2][1].replace(b"PERL5LIB= prove", b"PERL5LIB= true"), 1),
                current.replace(RAW_READINESS_CI_INSERTIONS[0][1],
                                RAW_READINESS_CI_INSERTIONS[0][1].replace(b"metadata.t", b"missing.t"), 1),
                current.replace(b"require_tracked_file t/actionir_nested_block_source_spans.t\n", b"", 1),
                current.replace(b"perl -c -Iperl t/actionir_nested_block_source_spans.t\n", b"", 1),
                current.replace(b" t/actionir_nested_block_source_spans.t t/actionir_raw_dependency_compatibility.t\n",
                                b" t/actionir_raw_dependency_compatibility.t\n", 1),
                current.replace(b"require_tracked_file t/actionir_raw_dependency_compatibility.t\n", b"", 1),
                current.replace(b"perl -c -Iperl t/actionir_raw_dependency_compatibility.t\n", b"", 1),
                current.replace(b" t/actionir_raw_dependency_compatibility.t\n", b"\n", 1),
            )
            altered += tuple(current.replace(insertion, b"", 1)
                             for _, insertion in SCALAR_RECEIVER_COPY_CI_INSERTIONS)
            altered += tuple(current.replace(insertion, insertion * 2, 1)
                             for _, insertion in SCALAR_RECEIVER_COPY_CI_INSERTIONS)
            altered += (
                current.replace(b"prove -Iperl t/actionir_receiver_scalar_copy.t\n",
                                b"true t/actionir_receiver_scalar_copy.t\n", 1),
                current.replace(b"perl -c -Iperl t/actionir_receiver_scalar_copy.t\n",
                                b"perl -c -Iperl t/other_copy.t\n", 1),
                current.replace(b"require_tracked_file t/actionir_receiver_scalar_copy_probe.pl\n", b"", 1),
                current.replace(b"perl -c -Iperl t/actionir_receiver_scalar_copy_probe.pl\n", b"", 1),
            )
            altered += tuple(current.replace(insertion, b"", 1)
                             for _, insertion in KNOWLEDGE_HEADER_GATE_CI_INSERTIONS)
            altered += tuple(current.replace(insertion, insertion * 2, 1)
                             for _, insertion in KNOWLEDGE_HEADER_GATE_CI_INSERTIONS)
            altered += (
                current.replace(b"PERL5LIB= prove t/knowledge_map_header_lists.t\n",
                                b"PERL5LIB= true t/knowledge_map_header_lists.t\n", 1),
                current.replace(b"require_tracked_file t/knowledge_map_header_lists.t\n",
                                b"require_tracked_file t/other_header_lists.t\n", 1),
                current.replace(b"require_tracked_file t/knowledge_map_header_lists.t\n", b"", 1),
            )
            altered += tuple(current.replace(insertion, b"", 1)
                             for _, insertion in PRIVATE_FACTORY_FIXTURE_CI_INSERTIONS)
            altered += tuple(current.replace(insertion, insertion * 2, 1)
                             for _, insertion in PRIVATE_FACTORY_FIXTURE_CI_INSERTIONS)
            block = PRIVATE_FACTORY_FIXTURE_CI_INSERTIONS[0][1]
            for path in PRIVATE_FACTORY_FIXTURE_PATHS:
                line = b" " + path.encode() + b"\n"
                require(block.count(line) == 1, "private fixture path is not unique in its block")
                altered += (current.replace(block, block.replace(line, b"", 1), 1),
                            current.replace(block, block.replace(line, line * 2, 1), 1))
            altered += (
                current.replace(b'PERL5OPT= prove -Iperl "${private_factory_suites[@]}"',
                                b'PERL5OPT= true "${private_factory_suites[@]}"', 1),
                current.replace(b' perl -c -Iperl "$private_factory_input"',
                                b' true "$private_factory_input"', 1),
                current.replace(b' require_tracked_file "$private_factory_input"',
                                b' true "$private_factory_input"', 1),
                current.replace(b" t/actionir_default_object_capture.t\n",
                                b" t/other_private_fixture.t\n", 1),
            )
            altered += tuple(current.replace(insertion, b"", 1)
                             for _, insertion in SIGNED_ARRAY_SELECTOR_CI_INSERTIONS)
            altered += tuple(current.replace(insertion, insertion * 2, 1)
                             for _, insertion in SIGNED_ARRAY_SELECTOR_CI_INSERTIONS)
            altered += (
                current.replace(b"PERL5LIB= prove -Iperl t/signed_array_selector_perl_contract.t\n",
                                b"PERL5LIB= true t/signed_array_selector_perl_contract.t\n", 1),
                current.replace(b"perl -c -Iperl t/signed_array_selector_perl_contract.t\n",
                                b"true t/signed_array_selector_perl_contract.t\n", 1),
                current.replace(b"require_tracked_file t/signed_array_selector_perl_contract.t\n",
                                b"true t/signed_array_selector_perl_contract.t\n", 1),
                current.replace(b"require_tracked_file tests/numeric-codeblocks/signed-array-selectors.json\n",
                                b"require_tracked_file tests/numeric-codeblocks/missing-signed-array-selectors.json\n", 1),
            )
            altered += tuple(current.replace(insertion, b"", 1) for _, insertion in RESTORATION_CI_INSERTIONS)
            altered += tuple(current.replace(insertion, insertion * 2, 1) for _, insertion in RESTORATION_CI_INSERTIONS)
            altered += (current.replace(RESTORATION_CI_INSERTIONS[0][1],
                                        RESTORATION_CI_INSERTIONS[0][1].replace(b'== Darwin', b'== Linux'), 1),)
            altered += tuple(current.replace(insertion, b"", 1) for _, insertion in TASK_EVIDENCE_CI_INSERTIONS)
            altered += tuple(current.replace(insertion, insertion * 2, 1) for _, insertion in TASK_EVIDENCE_CI_INSERTIONS)
            for path in TASK_EVIDENCE_CI_PATHS:
                presence = b'require_tracked_file ' + path.encode() + b'\n'
                execution = b'bash "$REPO_ROOT/tools/run_python_project_data.sh" ' + path.encode() + b'\n'
                require(current.count(presence) == current.count(execution) == 1,
                        'task-evidence selector is not unique')
                altered += (current.replace(presence, b'', 1),
                            current.replace(execution, b'true\n', 1),
                            current.replace(execution, execution.replace(path.encode(), b'tools/unreviewed.py'), 1))
            verify = verify_governance_precursor
            reasons = ("governance registration mismatch:", "unreviewed governance drift:")
        elif source == "tools/test_perl_project_data_storage.sh":
            # Keep every original reason-sensitive falsifier on its actual old
            # 29-owner stage. New source/data denials are independent above.
            current = restore_perl_storage_inventory(source, current, read=storage_read)
            altered = (current + b"# unreviewed edit\n",) + tuple(
                current.replace(replacement, historical, 1)
                for historical, replacement in PERL_STORAGE_REPLACEMENTS
            ) + (current.replace(PERL_STORAGE_REPLACEMENTS[2][1],
                                 PERL_STORAGE_REPLACEMENTS[2][1] * 2, 1),
                 current.replace(b" t/knowledge_map_header_lists.t; do\n", b"; do\n", 1),
                 current.replace(b" t/knowledge_map_header_lists.t; do\n",
                                 b" t/other_header_lists.t; do\n", 1),
                 current.replace(b"== 29 ))", b"== 28 ))", 1))
            verify = verify_perl_storage_census_evolution
            reasons = ("Perl storage registration mismatch:", "unreviewed Perl storage drift:")
        elif source == "t/phase0_regression.t":
            count_first_current = current
            current = restore_count_first_regressions(source, current)
            drop_current = current
            current = restore_drop_generated_regressions(source, current)
            numeric_current = current
            current = restore_scalar_numeric_regressions(source, current)
            before = git("show", f"{SIGNATURE_BEFORE}:{source}")
            # Isolate the original signature controls from the new recurrence.
            owned = signature_subtest(current.replace(OCCURRENCE_INSERTION + OCCURRENCE_ANCHOR,
                                                       OCCURRENCE_ANCHOR, 1))
            altered = (
                current.replace(owned, signature_subtest(before), 1),
                current.replace(owned, owned.replace(b"    done_testing();\n",
                                                    b"    plan tests => 8;\n", 1), 1),
                current + b"# unreviewed edit outside the owned subtest\n",
                current.replace(OCCURRENCE_INSERTION, b"", 1),
                current.replace(OCCURRENCE_INSERTION, OCCURRENCE_INSERTION * 2, 1),
                current.replace(OCCURRENCE_INSERTION,
                                OCCURRENCE_INSERTION.replace(b"    plan tests => 2;\n",
                                                             b"    plan tests => 1;\n"), 1),
            )
            table = json.loads(read_relative("docs/checkpoints/" + RAW_READINESS_OWNER + "-compatibility-oracles.json"))
            altered += tuple(current.replace(row["assertions"][0]["after"].encode(),
                                             row["assertions"][0]["before"].encode(), 1)
                             for row in table["subtests"])
            insertion = boundary_recurrence(current)
            altered += (
                current.replace(insertion, b"", 1),
                current.replace(insertion, insertion * 2, 1),
                current.replace(insertion, insertion.replace(b"my @cases", b"my @other_cases", 1), 1),
                current.replace(insertion, insertion.replace(b"is_deeply", b"ok", 1), 1),
                current.replace(insertion, insertion.replace(b'"a,b,c"', b'"a"', 1), 1),
                current.replace(insertion, insertion.replace(b"runtime_ctx_ref =>", b"other_ctx_ref =>", 1), 1),
                current.replace(COMPILER_SCAN_AFTER, COMPILER_SCAN_BEFORE, 1),
                current.replace(COMPILER_SCAN_AFTER, COMPILER_SCAN_AFTER * 2, 1),
                current.replace(COMPILER_SCAN_AFTER, COMPILER_SCAN_AFTER.replace(b"sub {", b"sub { return;"), 1),
                current.replace(COMPILER_SCAN_AFTER, COMPILER_SCAN_AFTER.replace(b"_scan_executable_contract_ir_events", b"_other_scan"), 1),
            )
            inverse_table = json.loads(read_relative(EVALUATED_VALUES_TABLE))
            for fragment_record in inverse_table["hunks"]:
                fragment = fragment_record["after"].encode()
                require(current.count(fragment) == 1,
                        "evaluated-value control registration mismatch: " + source)
                changed = bytes([fragment[0] ^ 1]) + fragment[1:]
                altered += (current.replace(fragment, b"", 1),
                            current.replace(fragment, fragment * 2, 1),
                            current.replace(fragment, changed, 1))
            # Keep every older reason-sensitive control on its original source
            # stage, then exercise each new numeric registration on current bytes.
            for numeric_hunk in scalar_numeric_table(source)["hunks"]:
                fragment = numeric_hunk["after"].encode()
                require(numeric_current.count(fragment) == 1,
                        "numeric control registration mismatch: " + source)
                changed = bytes([fragment[0] ^ 1]) + fragment[1:]
                altered += (numeric_current.replace(fragment, b"", 1),
                            numeric_current.replace(fragment, fragment * 2, 1),
                            numeric_current.replace(fragment, changed, 1))
            # All644 previous controls retain their exact pre-drop source stage.
            # The two complete new subtests get omission/duplication/corruption.
            for drop_hunk in drop_generated_table(source)["hunks"]:
                fragment = drop_hunk["after"].encode()
                require(drop_current.count(fragment) == 1,
                        "drop control registration mismatch: " + source)
                changed = bytes([fragment[0] ^ 1]) + fragment[1:]
                altered += (drop_current.replace(fragment, b"", 1),
                            drop_current.replace(fragment, fragment * 2, 1),
                            drop_current.replace(fragment, changed, 1))
            # Preserve all650 previous falsifiers at their original source stages.
            # Each new complete guard line has independent absence/duplication/change.
            for count_first_hunk in count_first_table(source)["hunks"]:
                fragment = count_first_hunk["after"].encode()
                require(count_first_current.count(fragment) == 1,
                        "count/first control registration mismatch: " + source)
                changed = bytes([fragment[0] ^ 1]) + fragment[1:]
                altered += (count_first_current.replace(fragment, b"", 1),
                            count_first_current.replace(fragment, fragment * 2, 1),
                            count_first_current.replace(fragment, changed, 1))
            verify = verify_signature_regression_evolution
            reasons = ("raw-readiness oracle assertion mismatch:", "occurrence regression registration mismatch:", "unreviewed signature-regression drift:",
                       "unreviewed signature-regression history:", "signature regression marker mismatch:",
                       "boundary recurrence registration mismatch:", "compiler scanner mock registration mismatch:",
                       "evaluated-value regression registration mismatch:",
                       "numeric regression registration mismatch:",
                       "drop regression registration mismatch:",
                       "count/first regression registration mismatch:")
        elif source == "perl/LinkedSpec/ActionIR/Contracts.pm":
            altered = (
                current + b"# unreviewed boundary contract edit\n",
                current.replace(BOUNDARY_IMPORT, b"", 1),
                current.replace(BOUNDARY_IMPORT, BOUNDARY_IMPORT * 2, 1),
                current.replace(BOUNDARY_LOOP_AFTER, BOUNDARY_LOOP_BEFORE, 1),
                current.replace(BOUNDARY_LOOP_AFTER, BOUNDARY_LOOP_AFTER * 2, 1),
                current.replace(BOUNDARY_LOOP_AFTER,
                                BOUNDARY_LOOP_AFTER.replace(b"_decode_recognized_labels", b"_other_decoder"), 1),
            )
            altered += (
                current.replace(b"return _bind_emission_dependency($cb)", b"return $cb", 1),
                current.replace(b"return _register_native_contracts([", b"return [", 1),
                current.replace(b"sub _register_native_contracts {", b"sub _other_native_contracts {", 1),
                current.replace(b"SourceEmissions::_invoke_emission_dependency($callback", b"SourceEmissions::_invoke_other_dependency($callback", 1),
            )
            verify = verify_boundary_contract_evolution
            reasons = ("boundary contract registration mismatch:", "unreviewed boundary contract drift:",
                       "unreviewed Contracts factory capture drift:")
        elif source == "tools/check_public_aggregate_selector_surface.py":
            line = b"EXPECTED_CLASSIFIED_REFERENCE_COUNT = 40\n"
            altered = (
                current + b"# unreviewed edit\n",
                current.replace(line, b"", 1),
                current.replace(line, line * 2, 1),
                current.replace(line, b"EXPECTED_CLASSIFIED_REFERENCE_COUNT = 39\n", 1),
                current.replace(b"reference_count = check_exact_references(paths)", b"reference_count = 0", 1),
                current.replace(b"EXPECTED_PUBLIC_FILE_COUNT = 70", b"EXPECTED_PUBLIC_FILE_COUNT = 69", 1),
            )
            altered += tuple(current.replace(fragment, b"", 1)
                             for _, fragment in SELECTOR_LITERAL_PATTERN_UPDATES)
            altered += tuple(current.replace(fragment, fragment * 2, 1)
                             for _, fragment in SELECTOR_LITERAL_PATTERN_UPDATES)
            altered += tuple(current.replace(fragment, fragment.replace(b"false", b"False", 1), 1)
                             for _, fragment in SELECTOR_LITERAL_PATTERN_UPDATES)
            verify = verify_selector_governance_evolution
            reasons = ("selector governance registration mismatch:", "unreviewed selector governance drift:")
        else:
            raise ValueError(f"unapproved governance control source: {source}")
        require(all(candidate != current for candidate in altered),
                f"governance controls must change actual bytes: {source}")
        controls_by_source[source] = 0
        for contents in altered:
            try:
                verify(source, contents, row["historical"])
            except ValueError as error:
                require(str(error).startswith(reasons),
                        "unrelated error substituted for governance rejection")
                governance_controls += 1
                controls_by_source[source] += 1
            else:
                raise ValueError("governance corruption control did not reject")
    runtime_controls = {}
    for row in report.get("runtime_source_updates", []):
        source = row["path"]
        current = evolution_source(source)
        verifier = {RUST_NUMERIC_OWNER: verify_rust_numeric_evolution,
                    RUST_SIGNED_OWNER: verify_rust_signed_evolution,
                    DART_SIGNED_OWNER: verify_dart_signed_evolution}[row["owner"]]
        if row["owner"] == DART_SIGNED_OWNER:
            altered = (
                current + b"\n// unreviewed Dart runtime edit\n",
                current.replace(b"collection.length + index", b"collection.length - index", 1),
                current.replace(b"Object get pathValue => key ?? index!;",
                                b"Object get pathValue => key ?? 0;", 1),
            )
        elif source == 'rust/Cargo.toml':
            altered = (
                current + b"\n# unreviewed numeric edit\n",
                current.replace(b'"float_roundtrip"', b'"arbitrary_precision"', 1),
                current.replace(b'{ version = "1", features = ["float_roundtrip"] }', b'"1"', 1),
            )
        else:
            altered = (
                current + b"\n// unreviewed runtime edit\n",
                current.replace(b"fn negative_array_index(", b"fn unreviewed_negative_array_index(", 1),
                current.replace(b"linkedspec_core::numeric::nonnegative_integer_to_usize(*number)",
                                b"Some(*number as usize)", 1) if row["owner"] == RUST_NUMERIC_OWNER
                    else current.replace(b"resolved_index: items.len() as i128 + index,",
                                         b"resolved_index: (items.len() as f64 + *index as f64) as i128,", 1),
            )
        require(all(candidate != current for candidate in altered),
                "runtime controls must change actual bytes")
        for candidate in altered:
            try:
                verifier(source, candidate, row["historical"])
            except ValueError as error:
                language = 'Dart' if row["owner"] == DART_SIGNED_OWNER else 'Rust'
                expected = 'numeric' if row["owner"] == RUST_NUMERIC_OWNER else 'runtime'
                require(str(error) == f"unreviewed {language} {expected} drift: {source}",
                        "unrelated error substituted for runtime rejection")
            else:
                raise ValueError("runtime corruption control did not reject")
        runtime_controls[source] = len(altered)
    support_controls = []
    numeric = next((row for row in report.get("runtime_source_updates", [])
                    if row["owner"] == RUST_NUMERIC_OWNER), None)
    if numeric:
        numeric_read, _ = numeric_support_reader(read_relative, images)
        for support in RUST_NUMERIC_SUPPORT:
            contents = numeric_read(support)
            changed = contents + b"\n// unreviewed numeric support edit\n"
            def support_reader(path):
                return changed if path == support else numeric_read(path)
            try:
                verify_rust_numeric_evolution(numeric["path"], evolution_source(numeric["path"]),
                                              numeric["historical"], read=support_reader)
            except ValueError as error:
                require(str(error) == f"unreviewed Rust numeric support drift: {support}",
                        "unrelated error substituted for support rejection")
            else:
                raise ValueError("numeric support corruption control did not reject")
            support_controls.append(support)
    scope_predecessor = factory.reference_scope_migration.read_before
    lua_predecessor = lua_audit_predecessor(scope_predecessor)
    return {"corrupted_inputs_rejected": list(targets), "outside_paths_rejected": 2,
            "governance_mutations_rejected": governance_controls,
            "governance_mutations_by_source": controls_by_source,
            "runtime_source_mutations_rejected": sum(runtime_controls.values()),
            "runtime_source_mutations_by_source": runtime_controls,
            "numeric_support_mutations_rejected": support_controls,
            "current_numeric_support_mutations_rejected": falsify_current_numeric_support(images),
            "first_image_evolution_overlap_rejected": falsify_first_image_evolution_overlap(),
            "storage_inventory_mutations_rejected": storage_controls,
            "current_storage_support_mutations_rejected": falsify_perl_storage_support(images),
            "current_image_mutations_rejected": images.falsify(report["latest_source_inputs"], fixture_read),
            "current_product_image_declarations_rejected": images.falsify_declarations(report["latest_source_inputs"], fixture_read),
            "current_product_successor_mutations_rejected": falsify_product_successors(successor_read, images, transitions),
            "phase0_fixture_mutations_rejected": falsify_phase0_fixture(images),
            "phase0_value_fixture_mutations_rejected": falsify_phase0_value_fixture(images),
            "phase0_handler_fixture_mutations_rejected": falsify_phase0_handler_fixture(images),
            "phase0_runtime_fixture_mutations_rejected": falsify_phase0_runtime_fixture(images),
            "phase0_assertion_fixture_mutations_rejected": falsify_phase0_assertion_fixture(images),
            "ram_preflight_ci_mutations_rejected": ram_controls,
            "generated_artifact_ci_mutations_rejected": policy_controls,
            "monitor_retention_ci_mutations_rejected": monitor_controls,
            "generated_artifact_declaration_mutations_rejected": declaration_controls,
            "task_index_source_mutations_rejected": task_index_controls,
            "owned_dart_ci_mutations_rejected": falsify_owned_dart_ci(),
            "owned_progressive_source_mutations_rejected": falsify_owned_progressive_sources(),
            "owned_dart_action_source_mutations_rejected": falsify_owned_dart_action_source(),
            "owned_dart_storage_source_mutations_rejected": falsify_owned_dart_storage_source(),
            "owned_rust_observation_source_mutations_rejected": falsify_owned_rust_observation_source(),
            "owned_factory_source_mutations_rejected": falsify_owned_factory_source(),
            "lua_audit_source_mutations_rejected": falsify_lua_audit_predecessor(),
            "lua_diagnostic_consumer_mutations_rejected": falsify_current_source_stage(owned_lua_diagnostic_consumer_stage),
            "lua_classifier_migration_mutations_rejected": falsify_current_source_stage(
                owned_lua_classifier_migration_stage, owned_lua_diagnostic_consumer_stage().read_before),
            "constructor_admission_mutations_rejected": falsify_current_source_stage(owned_current_constructor_admission_stage, scope_predecessor),
            "staged_diagnostic_admission_mutations_rejected": falsify_current_source_stage(
                owned_staged_diagnostic_admission_stage, perl_ptchange_storage_predecessor(scope_predecessor)),
            "dart_runtime_successor_mutations_rejected": falsify_current_source_stage(owned_current_dart_runtime_successor_stage, read_relative),
            "post_constructor_runtime_mutations_rejected": falsify_current_source_stage(owned_dart_post_constructor_stage),
            "matching_runtime_successor_mutations_rejected": falsify_current_source_stage(owned_dart_matching_successor_stage),
            "staged_diagnostic_source_mutations_rejected": falsify_current_source_stage(owned_staged_diagnostic_source_stage, lua_predecessor)}


def verify_summary(report, text):
    labels = dict(zip(RUNTIMES, ("Perl", "Rust", "Dart", "Julia", "PUC Lua", "LuaJIT")))
    for runtime in RUNTIMES:
        nesting = report["matrices"]["1.2.3"][runtime]
        context = report["matrices"]["2.7"][runtime]
        child = report["matrices"]["3.5"][runtime]
        require(nesting["routes"] == context["routes"] and
                nesting["retained"] == context["retained"], "combined route table loses a distinction")
        row = (f"| {labels[runtime]} | {nesting['routes']} | {nesting['retained']} | "
               f"{nesting['recoveries']} / {context['recoveries']} | {child['matched']} | "
               f"{child['retained']} | {child['per_call']} |")
        require(text.splitlines().count(row) == 1, f"summary route mismatch: {runtime}")


if __name__ == "__main__":
    result = audit_evidence()
    result["controls"] = falsify(result)
    summary = read_relative("docs/language-readiness/objective-reconciliation.md").decode()
    verify_summary(result, summary)
    try:
        verify_summary(result, summary.replace("| 28 / 68 |", "| 29 / 68 |", 1))
    except ValueError:
        result["controls"]["summary_recovery_inflation_rejected"] = True
    else:
        raise ValueError("summary recovery inflation control did not reject")
    print(json.dumps(result, indent=2, sort_keys=True))
