# Perl strict Lispish with the historical Lispish head/tail AST.
# Explicit anchors make every dispatch contiguous, including the final error edge.
Document::
I {
 if(matches(input_slice(0, cursor_pos()), /[^ \t\r\n\f\x0B]/));
  exit_now(20);
 endif();
 forms = []
}
 -> Trivia
 -> Form { push(forms, call(Form)) }
 -> Form[1] { exit_now(26) }
 -> Bracket[1] { exit_now(27) }
 -> Brace[1] { exit_now(28) }
 -> Invalid { exit_now(21) }
LX {
 if(num_ne(cursor_pos(), input_end_pos()));
  exit_now(21);
 endif();
 return(copy(forms))
}

OneForm:
 -> Trivia
 -> Form { return(call(Form)) }
 -> Form[1] { exit_now(26) }
 -> Bracket[1] { exit_now(27) }
 -> Brace[1] { exit_now(28) }
 -> Invalid { exit_now(21) }
LX {
 if(num_ne(cursor_pos(), input_end_pos()));
  exit_now(21);
 endif();
 return(undef)
}

Form: /\G\(/ /\G\)/
I { word = []; tail = []; head = undef; has_head = undef }
 -> Form {
   if(is_nonempty(word));
    if(is_empty(has_head));
     head = join_values("", word);
     has_head = 1;
    else();
     push(tail, join_values("", word));
    endif();
    word = [];
   endif();
   value = call(Form);
   if(is_empty(has_head));
    head = value;
    has_head = 1;
   else();
    push(tail, value);
   endif()
 }
 -> Space {
   if(is_nonempty(word));
    if(is_empty(has_head));
     head = join_values("", word);
     has_head = 1;
    else();
     push(tail, join_values("", word));
    endif();
    word = [];
   endif()
 }
 -> Quote { push(word, match_group(0)) }
 -> FlatBracket { push(word, match_text()) }
 -> Bracket { push(word, call(Bracket)) }
 -> FlatBrace { push(word, match_group(0)) }
 -> Brace { push(word, call(Brace)) }
 -> Other { push(word, match_text()) }
 -> BadQuote { exit_now(23) }
 -> Bracket[1] { exit_now(27) }
 -> Brace[1] { exit_now(28) }
 -> Comment
 -> Form[1] {
   if(is_nonempty(word));
    if(is_empty(has_head));
     head = join_values("", word);
     has_head = 1;
    else();
     push(tail, join_values("", word));
    endif();
   endif();
   if(has_head);
    if(is_nonempty(tail));
     return(array(head, copy(tail)));
    else();
     return(array(head, undef));
    endif();
   else();
    return([undef]);
   endif()
 }
 -> Invalid { exit_now(21) }
LX { exit_now(22) }

Bracket: /\G\[/ /\G\]/
 -> Bracket { call(Bracket) }
 -> BracketText
 -> Bracket[1] { return(cat("[", capture_slice(), "]")) }
 -> Invalid { exit_now(21) }
LX { exit_now(24) }

Brace: /\G(?<!\\)\{/ /\G(?<!\\)\}/
 -> Brace { call(Brace) }
 -> Quote
 -> SingleQuote
 -> BadQuote { exit_now(23) }
 -> BadSingleQuote { exit_now(29) }
 -> BraceText
 -> Brace[1] { return(capture_slice()) }
 -> Invalid { exit_now(21) }
LX { exit_now(25) }

Trivia: /\G(?:\s+|;[^\n]*(?:\n|\z))/
Space: /\G\s+/
Comment: /\G;[^\n]*(?:\n|\z)/
Quote: /\G"([^"]*+(?:(?<=\\)"[^"]*+)*+)(?<!\\)"/
SingleQuote: /\G'[^']*+(?:(?<=\\)'[^']*+)*+(?<!\\)'/
BadQuote: /\G"/
BadSingleQuote: /\G'/
FlatBracket: /\G\[[^\[\]]++\]/
FlatBrace: /\G(?<!\\)\{([^{}"']*+)(?<!\\)\}/
Other: /\G[^\s"{}()\[\];]+/
BracketText: /\G[^\[\]]+/
BraceText: /\G(?:[^{}"']++|(?<=\\)[{}])++/
Invalid: /\G[\s\S]/
