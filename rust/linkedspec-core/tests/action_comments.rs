//! A comment belongs to the space between statements, never to a literal.

use linkedspec_core::expr::{CodeBlock, Expr};

const PARSERS: [fn(&str) -> Result<CodeBlock, String>; 2] =
    [CodeBlock::parse, CodeBlock::parse_with_callable_candidates];

#[test]
fn comments_preserve_the_executable_statement_and_its_successor() {
    for parse in PARSERS {
        for statement in [
            "name = \"ok\"",
            "set(name, 'ok')",
            "next",
            "text.trim",
            "out = +(3,4)",
            "out = -(10,3)",
            "out = /(14,2)",
            "return(7)",
        ] {
            let expected = parse(&format!("{statement}; return(1)")).unwrap();
            for newline in ["\n", "\r", "\r\n"] {
                for gap in ["", " ", "; ", ";; "] {
                    let source = format!(
                        "# intro{newline}{statement}{gap}# stray [0]=7 .fake!(){newline}return(1) # eof"
                    );
                    let block = parse(&source).unwrap_or_else(|e| panic!("{source:?}: {e}"));
                    assert_eq!(block, expected, "{source:?}");
                }
            }
        }
        assert!(parse("# only").unwrap().statements.is_empty());
        assert!(parse("return(1) return(2) # missing separator").is_err());
        assert!(parse("name = # missing expression\nreturn(1)").is_err());
    }
}

#[test]
fn comments_leave_literal_hashes_and_decoded_offsets_intact() {
    for parse in PARSERS {
        for newline in ["\n", "\r", "\r\n"] {
            let prefix =
                format!("note = \"é#🦀\"; rx = /(x)#y/ # λ ) }}{newline}# comment{newline}");
            let write = "out['clé'] = 7";
            let block = parse(&format!("{prefix}{write}# ignored")).unwrap();
            let literals = parse("note = \"é#🦀\"; rx = /(x)#y/").unwrap();
            assert_eq!(block.statements[..2], literals.statements);
            let Expr::AssignScalar { value, .. } = &block.statements[1].expr else {
                panic!("expected regex assignment");
            };
            assert!(matches!(value.as_ref(), Expr::RegexLiteral { pattern } if pattern == "(x)#y"));
            let Expr::AssignNestedAccess {
                source,
                source_span,
                ..
            } = &block.statements[2].expr
            else {
                panic!("expected a nested write");
            };
            assert_eq!(source, write);
            assert_eq!(source_span.start, prefix.chars().count());
            assert_eq!(
                source_span.end,
                prefix.chars().count() + write.chars().count()
            );
            // Keep the same ownership of horizontal space as the ordinary
            // semicolon separator, including in the nested write's raw span.
            assert_eq!(
                parse(&format!("{prefix}{write} # ignored")).unwrap(),
                parse(&format!("{prefix}{write} ;")).unwrap()
            );
        }
    }
}

#[test]
fn control_branches_and_value_blocks_ignore_comment_syntax() {
    for parse in PARSERS {
        for (commented, plain) in [
            (
                "if(true) { # branch\nx=1 # }\n} # tail\nelse { x=2 }",
                "if(true) { x=1 } else { x=2 }",
            ),
            (
                "switch(x) { # start\ncase(1) { x=1 } # fake }\ndefault { x=2 } }",
                "switch(x) { case(1) { x=1 } default { x=2 } }",
            ),
            ("out = { # key: value\n7 }", "out = { 7 }"),
        ] {
            assert_eq!(parse(commented).unwrap(), parse(plain).unwrap());
        }
    }
}
