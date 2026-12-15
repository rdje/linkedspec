//! Suffix lookahead may cross a newline only when it finds a continuation.

use linkedspec_core::expr::{CodeBlock, Expr};

const PARSERS: [fn(&str) -> Result<CodeBlock, String>; 2] =
    [CodeBlock::parse, CodeBlock::parse_with_callable_candidates];

#[test]
fn reads_and_assignments_keep_the_following_statement() {
    for parse in PARSERS {
        for value in [
            "seed",
            "items[0]",
            "table['n']",
            "array(7)[0]",
            "rows[0]['n']",
        ] {
            for first in [value.to_owned(), format!("copied = {value}")] {
                let expected = parse(&format!("{first}; out = 7")).unwrap();
                assert_eq!(expected.statements.len(), 2);
                for gap in ["\n", "\r", "\r\n", " \t\n  ", "# [0]\n", " # .trim()\r\n"] {
                    let source = format!("{first}{gap}out = 7");
                    let block = parse(&source).unwrap_or_else(|e| panic!("{source:?}: {e}"));
                    assert_eq!(block, expected, "{source:?}");
                }
                // An indexed read before '=' can also trigger a nested-write
                // diagnostic. Use a call to isolate the separator diagnostic.
                assert!(parse(&format!("{first} \tout = 7")).is_err());
                let invalid = format!("{first} \treturn(7)");
                assert!(
                    parse(&invalid)
                        .unwrap_err()
                        .contains("expected ';' or newline")
                );
            }
        }
    }
}

#[test]
fn suffixes_keep_their_multiline_meaning() {
    for parse in PARSERS {
        for (base, suffix) in [
            ("array", "(7)"),
            ("items", "[0]"),
            ("items[0]", "['n']"),
            ("text", ".trim()"),
            ("items[0]", ".trim()"),
        ] {
            let expected = parse(&format!("value = {base}{suffix}; return(value)")).unwrap();
            for gap in [" ", "\n", " \t\r\n  ", "\r"] {
                let source = format!("value = {base}{gap}{suffix}\nreturn(value)");
                let block = parse(&source).unwrap_or_else(|e| panic!("{source:?}: {e}"));
                assert_eq!(block, expected, "{source:?}");
            }
        }
        for source in ["name\n(", "name\n[", "name\n.", "items[0]\n["] {
            assert!(parse(source).is_err(), "{source:?}");
        }
    }
}

#[test]
fn nested_write_source_ends_before_the_line_break() {
    for parse in PARSERS {
        for value in ["seed", "items[0]"] {
            let write = format!("out[\"clé🦀\"] = {value}");
            let prefix = format!("{write}\r\n");
            let next = "out[\"copy\"] = 1";
            let block = parse(&format!("{prefix}{next}")).unwrap();
            for (stmt, text, start) in [
                (&block.statements[0], write.as_str(), 0),
                (&block.statements[1], next, prefix.chars().count()),
            ] {
                let Expr::AssignNestedAccess {
                    source,
                    source_span,
                    ..
                } = &stmt.expr
                else {
                    panic!("expected nested write");
                };
                assert_eq!(source, text);
                assert_eq!(source_span.start, start);
                assert_eq!(source_span.end, start + text.chars().count());
            }
        }
    }
}
