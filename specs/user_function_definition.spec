# =============================================================================
# user_function_definition.spec — top-level user-function definition parser
# =============================================================================
#
# This focused grammar owns the `fn name(params) { body }` definition shell used
# by the staged function-body prototype. It returns source-ordered
# `function_definition` records with exact body payload text and source
# provenance. It deliberately does not parse the body language; the returned
# `body_payload` is the text island consumed by later staged parsing.
# `body_parse_job` is the neutral parse-intent sidecar for that payload; it is
# metadata only in this prototype and does not execute the next parser inline.
# =============================================================================

# Rule paragraphs take precedence over malformed function lines such as fn::.
# Both rule-header positions use the pinned label class from specs/spec.spec.
user_function_definitions::
 -> codeblock_function_definition .push(definitions)
 -> variadic_function_definition .push(definitions)
 -> function_definition .push(definitions)
 -> rule_paragraph { next() }
 -> malformed_function_definition .push(definitions)
 LX { return(copy(definitions)) }

codeblock_function_definition: /(?m)^[ \t]*fn[ \t]+(?<name>[A-Za-z_]\w*)\s*\(\s*(?:(?<fixed_params>[A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)\s*,\s*)?(?<codeblock_param>[A-Za-z_]\w*)\s*:\s*codeblock\s*\)\s*\{/ /\}/
 -> double_quoted_string
 -> single_quoted_string
 -> slash_line_comment
 -> hash_line_comment
 -> regex_literal
 -> body_brace
 -> codeblock_function_definition[1] {
 return({
  "type" : "function_definition",
  "kind" : "user_function_definition",
  "version" : 1,
  "name" : entry_named(name),
  "fixed_params" : entry_named(fixed_params).split(/\s*,\s*/).trim_each().filter_nonempty(),
  "codeblock_param" : entry_named(codeblock_param),
  "parameter_kinds" : { entry_named(codeblock_param) : "codeblock" },
  "source_text" : input_slice(entry_start_pos(), -(match_end_pos(), entry_start_pos())),
  "source_span" : {
   "start" : entry_start_pos(),
   "end" : match_end_pos(),
   "line_start" : entry_start_line(),
   "line_end" : match_end_line()
  },
  "body_source" : capture_slice(),
  "body_span" : {
   "start" : entry_end_pos(),
   "end" : match_start_pos(),
   "line_start" : entry_end_line(),
   "line_end" : match_start_line()
  },
  "body_payload" : {
   "kind" : "staged_payload",
   "version" : 1,
   "node_kind" : "function_definition",
   "payload_kind" : "function_body",
   "parent_ast_path" : ["functions", "__pending_source_order__", "body_source"],
   "function_name" : entry_named(name),
   "fixed_params" : entry_named(fixed_params).split(/\s*,\s*/).trim_each().filter_nonempty(),
   "codeblock_param" : entry_named(codeblock_param),
   "parameter_kinds" : { entry_named(codeblock_param) : "codeblock" },
   "text" : capture_slice(),
   "source_span" : {
    "start" : entry_end_pos(),
    "end" : match_start_pos(),
    "line_start" : entry_end_line(),
    "line_end" : match_start_line()
   },
   "provenance" : [
    {
     "kind" : "source_slice",
     "source_span" : {
      "start" : entry_end_pos(),
      "end" : match_start_pos(),
      "line_start" : entry_end_line(),
      "line_end" : match_start_line()
     }
    }
   ]
  },
  "body_parse_job" : {
   "kind" : "parse_job",
   "version" : 1,
   "job_id" : cat("parse_job:function_body:", entry_named(name), ":actionir-body.spec:action_block"),
   "parent_ast_path" : ["functions", "__pending_source_order__", "body_source"],
   "node_kind" : "function_definition",
   "payload_kind" : "function_body",
   "function_name" : entry_named(name),
   "fixed_params" : entry_named(fixed_params).split(/\s*,\s*/).trim_each().filter_nonempty(),
   "codeblock_param" : entry_named(codeblock_param),
   "parameter_kinds" : { entry_named(codeblock_param) : "codeblock" },
   "text" : capture_slice(),
   "source_span" : {
    "start" : entry_end_pos(),
    "end" : match_start_pos(),
    "line_start" : entry_end_line(),
    "line_end" : match_start_line()
   },
   "parser_spec_id" : "actionir-body.spec",
   "top_rule" : "action_block",
   "result_policy" : "replace_field",
   "result_field" : "body_ast",
   "failure_policy" : "fail",
   "diagnostic_owner" : "function_body"
  }
 })
}
 LX { return({
  "type" : "function_definition_error",
  "kind" : "user_function_definition_error",
  "message" : "invalid or unbalanced user function definition",
  "source_text" : input_slice(entry_start_pos(), -(cursor_pos(), entry_start_pos())),
  "source_span" : {
   "start" : entry_start_pos(),
   "end" : cursor_pos(),
   "line_start" : entry_start_line(),
   "line_end" : cursor_line()
  }
 }) }

function_definition: /(?m)^[ \t]*fn[ \t]+(?<name>[A-Za-z_]\w*)\s*\(\s*(?<params>[A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)?\s*\)\s*\{/ /\}/
 -> double_quoted_string
 -> single_quoted_string
 -> slash_line_comment
 -> hash_line_comment
 -> regex_literal
 -> body_brace
 -> function_definition[1] {
 return({
  "type" : "function_definition",
  "kind" : "user_function_definition",
  "version" : 1,
  "name" : entry_named(name),
  "params" : entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty(),
  "arity" : count(entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty()),
  "source_text" : input_slice(entry_start_pos(), -(match_end_pos(), entry_start_pos())),
  "source_span" : {
   "start" : entry_start_pos(),
   "end" : match_end_pos(),
   "line_start" : entry_start_line(),
   "line_end" : match_end_line()
  },
  "body_source" : capture_slice(),
  "body_span" : {
   "start" : entry_end_pos(),
   "end" : match_start_pos(),
   "line_start" : entry_end_line(),
   "line_end" : match_start_line()
  },
  "body_payload" : {
   "kind" : "staged_payload",
   "version" : 1,
   "node_kind" : "function_definition",
   "payload_kind" : "function_body",
   "parent_ast_path" : ["functions", "__pending_source_order__", "body_source"],
   "function_name" : entry_named(name),
   "params" : entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty(),
   "arity" : count(entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty()),
   "text" : capture_slice(),
   "source_span" : {
    "start" : entry_end_pos(),
    "end" : match_start_pos(),
    "line_start" : entry_end_line(),
    "line_end" : match_start_line()
   },
   "provenance" : [
    {
     "kind" : "source_slice",
     "source_span" : {
      "start" : entry_end_pos(),
      "end" : match_start_pos(),
      "line_start" : entry_end_line(),
      "line_end" : match_start_line()
     }
    }
   ]
  },
  "body_parse_job" : {
   "kind" : "parse_job",
   "version" : 1,
   "job_id" : cat("parse_job:function_body:", entry_named(name), ":actionir-body.spec:action_block"),
   "parent_ast_path" : ["functions", "__pending_source_order__", "body_source"],
   "node_kind" : "function_definition",
   "payload_kind" : "function_body",
   "function_name" : entry_named(name),
   "params" : entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty(),
   "arity" : count(entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty()),
   "text" : capture_slice(),
   "source_span" : {
    "start" : entry_end_pos(),
    "end" : match_start_pos(),
    "line_start" : entry_end_line(),
    "line_end" : match_start_line()
   },
   "parser_spec_id" : "actionir-body.spec",
   "top_rule" : "action_block",
   "result_policy" : "replace_field",
   "result_field" : "body_ast",
   "failure_policy" : "fail",
   "diagnostic_owner" : "function_body"
  }
 })
}
 LX { return({
  "type" : "function_definition_error",
  "kind" : "user_function_definition_error",
  "message" : "invalid or unbalanced user function definition",
  "source_text" : input_slice(entry_start_pos(), -(cursor_pos(), entry_start_pos())),
  "source_span" : {
   "start" : entry_start_pos(),
   "end" : cursor_pos(),
   "line_start" : entry_start_line(),
   "line_end" : cursor_line()
  }
 }) }

variadic_function_definition: /(?m)^[ \t]*fn[ \t]+(?<name>[A-Za-z_]\w*)\s*\(\s*(?:(?<params>[A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)\s*,\s*)?\.\.\.(?<rest_param>[A-Za-z_]\w*)\s*\)\s*\{/ /\}/
 -> double_quoted_string
 -> single_quoted_string
 -> slash_line_comment
 -> hash_line_comment
 -> regex_literal
 -> body_brace
 -> variadic_function_definition[1] {
 return({
  "type" : "function_definition",
  "kind" : "user_function_definition",
  "version" : 2,
  "name" : entry_named(name),
  "signature" : {
   "kind" : "callable_signature",
   "version" : 1,
   "positional_params" : entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty(),
   "rest_param" : entry_named(rest_param),
   "min_arity" : count(entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty()),
   "max_arity" : undef
  },
  "source_text" : input_slice(entry_start_pos(), -(match_end_pos(), entry_start_pos())),
  "source_span" : {
   "start" : entry_start_pos(),
   "end" : match_end_pos(),
   "line_start" : entry_start_line(),
   "line_end" : match_end_line()
  },
  "body_source" : capture_slice(),
  "body_span" : {
   "start" : entry_end_pos(),
   "end" : match_start_pos(),
   "line_start" : entry_end_line(),
   "line_end" : match_start_line()
  },
  "body_payload" : {
   "kind" : "staged_payload",
   "version" : 1,
   "node_kind" : "function_definition",
   "payload_kind" : "function_body",
   "parent_ast_path" : ["functions", "__pending_source_order__", "body_source"],
   "function_name" : entry_named(name),
   "signature" : {
    "kind" : "callable_signature",
    "version" : 1,
    "positional_params" : entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty(),
    "rest_param" : entry_named(rest_param),
    "min_arity" : count(entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty()),
    "max_arity" : undef
   },
   "text" : capture_slice(),
   "source_span" : {
    "start" : entry_end_pos(),
    "end" : match_start_pos(),
    "line_start" : entry_end_line(),
    "line_end" : match_start_line()
   },
   "provenance" : [
    {
     "kind" : "source_slice",
     "source_span" : {
      "start" : entry_end_pos(),
      "end" : match_start_pos(),
      "line_start" : entry_end_line(),
      "line_end" : match_start_line()
     }
    }
   ]
  },
  "body_parse_job" : {
   "kind" : "parse_job",
   "version" : 1,
   "job_id" : cat("parse_job:function_body:", entry_named(name), ":actionir-body.spec:action_block"),
   "parent_ast_path" : ["functions", "__pending_source_order__", "body_source"],
   "node_kind" : "function_definition",
   "payload_kind" : "function_body",
   "function_name" : entry_named(name),
   "signature" : {
    "kind" : "callable_signature",
    "version" : 1,
    "positional_params" : entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty(),
    "rest_param" : entry_named(rest_param),
    "min_arity" : count(entry_named(params).split(/\s*,\s*/).trim_each().filter_nonempty()),
    "max_arity" : undef
   },
   "text" : capture_slice(),
   "source_span" : {
    "start" : entry_end_pos(),
    "end" : match_start_pos(),
    "line_start" : entry_end_line(),
    "line_end" : match_start_line()
   },
   "parser_spec_id" : "actionir-body.spec",
   "top_rule" : "action_block",
   "result_policy" : "replace_field",
   "result_field" : "body_ast",
   "failure_policy" : "fail",
   "diagnostic_owner" : "function_body"
  }
 })
}
 LX { return({
  "type" : "function_definition_error",
  "kind" : "user_function_definition_error",
  "message" : "invalid or unbalanced user function definition",
  "source_text" : input_slice(entry_start_pos(), -(cursor_pos(), entry_start_pos())),
  "source_span" : {
   "start" : entry_start_pos(),
   "end" : cursor_pos(),
   "line_start" : entry_start_line(),
   "line_end" : cursor_line()
  }
 }) }

body_brace: /\{/ /\}/
 -> double_quoted_string
 -> single_quoted_string
 -> slash_line_comment
 -> hash_line_comment
 -> regex_literal
 -> body_brace
 -> body_brace[1] { return_undef() }

double_quoted_string: /"(?:\\.|[^"])*"/
 I.return_undef()

single_quoted_string: /'(?:\\.|[^'])*'/
 I.return_undef()

slash_line_comment: /\/\/[^\n]*/
 I.return_undef()

hash_line_comment: /#[^\n]*/
 I.return_undef()

# A parenthesized slash candidate must leave an action boundary. Otherwise
# the candidate end can belong to a later pattern. Separate continuation
# assertions keep RGX from accepting an early delimiter in the lexical token.
regex_literal: /\/(?![ \t]*\((?:\\.|[^\/\\\n])*\/(?![A-Za-z]*[ \t]*[,;#:=+*%<>!?\-])(?![A-Za-z]*[ \t]*&&)(?![A-Za-z]*[ \t]*\|\|)(?![A-Za-z]*[ \t]*\.[ \t]*[A-Za-z_]\w*[ \t]*\()(?![A-Za-z]*[ \t]*(?:[)\]}][ \t]*)+(?:[,;.#:=+*%<>!&|?\-]|\b(?:else|elseif)\b|[A-Za-z_]\w*[ \t]*[(=:]|\/\/|\/(?:\\.|[^\/\\\n])+\/[A-Za-z]*(?=[ \t]*(?:#|\r?\n|$))|\r?\n|$))(?![A-Za-z]*[ \t]*\r?\n)(?![A-Za-z]*[ \t]*$))(?:\\.|[^\/\\\n])+\/[A-Za-z]*/
 I.return_undef()

malformed_function_definition: /(?m)^[ \t]*fn\b[^\n]*/
 I.return({
  "type" : "function_definition_error",
  "kind" : "user_function_definition_error",
  "message" : "invalid user function definition",
  "source_text" : entry_text(),
  "source_span" : {
   "start" : entry_start_pos(),
   "end" : entry_end_pos(),
   "line_start" : entry_start_line(),
   "line_end" : entry_end_line()
  }
 })

rule_paragraph: /(?ms)^[ \t]*[0-9A-Z_a-zªµ·ºÀ-ÖØ-öø-ˁˆ-ˑˠ-ˤˬˮ̀-ʹͶ-ͷͻ-ͽͿΆ-ΊΌΎ-ΡΣ-ϵϷ-ҁ҃-҇Ҋ-ԯԱ-Ֆՙՠ-ֈ֑-ֽֿׁ-ׂׄ-ׇׅא-תׯ-ײؐ-ؚؠ-٩ٮ-ۓە-ۜ۟-۪ۨ-ۼۿܐ-݊ݍ-ޱ߀-ߵߺ߽ࠀ-࠭ࡀ-࡛ࡠ-ࡪࡰ-ࢇࢉ-࢏ࢗ-ࣣ࣡-ॣ०-९ॱ-ঃঅ-ঌএ-ঐও-নপ-রলশ-হ়-ৄে-ৈো-ৎৗড়-ঢ়য়-ৣ০-ৱৼ৾ਁ-ਃਅ-ਊਏ-ਐਓ-ਨਪ-ਰਲ-ਲ਼ਵ-ਸ਼ਸ-ਹ਼ਾ-ੂੇ-ੈੋ-੍ੑਖ਼-ੜਫ਼੦-ੵઁ-ઃઅ-ઍએ-ઑઓ-નપ-રલ-ળવ-હ઼-ૅે-ૉો-્ૐૠ-ૣ૦-૯ૹ-૿ଁ-ଃଅ-ଌଏ-ଐଓ-ନପ-ରଲ-ଳଵ-ହ଼-ୄେ-ୈୋ-୍୕-ୗଡ଼-ଢ଼ୟ-ୣ୦-୯ୱஂ-ஃஅ-ஊஎ-ஐஒ-கங-சஜஞ-டண-தந-பம-ஹா-ூெ-ைொ-்ௐௗ௦-௯ఀ-ఌఎ-ఐఒ-నప-హ఼-ౄె-ైొ-్ౕ-ౖౘ-ౚ౜-ౝౠ-ౣ౦-౯ಀ-ಃಅ-ಌಎ-ಐಒ-ನಪ-ಳವ-ಹ಼-ೄೆ-ೈೊ-್ೕ-ೖ೜-ೞೠ-ೣ೦-೯ೱ-ೳഀ-ഌഎ-ഐഒ-ൄെ-ൈൊ-ൎൔ-ൗൟ-ൣ൦-൯ൺ-ൿඁ-ඃඅ-ඖක-නඳ-රලව-ෆ්ා-ුූෘ-ෟ෦-෯ෲ-ෳก-ฺเ-๎๐-๙ກ-ຂຄຆ-ຊຌ-ຣລວ-ຽເ-ໄໆ່-໎໐-໙ໜ-ໟༀ༘-༙༠-༩༹༵༷༾-ཇཉ-ཬཱ-྄྆-ྗྙ-ྼ࿆က-၉ၐ-ႝႠ-ჅჇჍა-ჺჼ-ቈቊ-ቍቐ-ቖቘቚ-ቝበ-ኈኊ-ኍነ-ኰኲ-ኵኸ-ኾዀዂ-ዅወ-ዖዘ-ጐጒ-ጕጘ-ፚ፝-፟፩-፱ᎀ-ᎏᎠ-Ᏽᏸ-ᏽᐁ-ᙬᙯ-ᙿᚁ-ᚚᚠ-ᛪᛮ-ᛸᜀ-᜕ᜟ-᜴ᝀ-ᝓᝠ-ᝬᝮ-ᝰᝲ-ᝳក-៓ៗៜ-៝០-៩᠋-᠍᠏-᠙ᠠ-ᡸᢀ-ᢪᢰ-ᣵᤀ-ᤞᤠ-ᤫᤰ-᤻᥆-ᥭᥰ-ᥴᦀ-ᦫᦰ-ᧉ᧐-᧚ᨀ-ᨛᨠ-ᩞ᩠-᩿᩼-᪉᪐-᪙ᪧ᪰-᪽ᪿ-᫝᫠-᫫ᬀ-ᭌ᭐-᭙᭫-᭳ᮀ-᯳ᰀ-᰷᱀-᱉ᱍ-ᱽᲀ-ᲊᲐ-ᲺᲽ-Ჿ᳐-᳔᳒-ᳺᴀ-ἕἘ-Ἕἠ-ὅὈ-Ὅὐ-ὗὙὛὝὟ-ώᾀ-ᾴᾶ-ᾼιῂ-ῄῆ-ῌῐ-ΐῖ-Ίῠ-Ῥῲ-ῴῶ-ῼ‌-‍‿-⁀⁔ⁱⁿₐ-ₜ⃐-⃥⃜⃡-⃰ℂℇℊ-ℓℕ℘-ℝℤΩℨK-ℹℼ-ℿⅅ-ⅉⅎⅠ-ↈⰀ-ⳤⳫ-ⳳⴀ-ⴥⴧⴭⴰ-ⵧⵯ⵿-ⶖⶠ-ⶦⶨ-ⶮⶰ-ⶶⶸ-ⶾⷀ-ⷆⷈ-ⷎⷐ-ⷖⷘ-ⷞⷠ-ⷿ々-〇〡-〯〱-〵〸-〼ぁ-ゖ゙-゚ゝ-ゟァ-ヿㄅ-ㄯㄱ-ㆎㆠ-ㆿㇰ-ㇿ㐀-䶿一-ꒌꓐ-ꓽꔀ-ꘌꘐ-ꘫꙀ-꙯ꙴ-꙽ꙿ-꛱ꜗ-ꜟꜢ-ꞈꞋ-Ƛ꟱-ꠧ꠬ꡀ-ꡳꢀ-ꣅ꣐-꣙꣠-ꣷꣻꣽ-꤭ꤰ-꥓ꥠ-ꥼꦀ-꧀ꧏ-꧙ꧠ-ꧾꨀ-ꨶꩀ-ꩍ꩐-꩙ꩠ-ꩶꩺ-ꫂꫛ-ꫝꫠ-ꫯꫲ-꫶ꬁ-ꬆꬉ-ꬎꬑ-ꬖꬠ-ꬦꬨ-ꬮꬰ-ꭚꭜ-ꭩꭰ-ꯪ꯬-꯭꯰-꯹가-힣ힰ-ퟆퟋ-ퟻ豈-舘並-龎ﬀ-ﬆﬓ-ﬗיִ-ﬨשׁ-זּטּ-לּמּנּ-סּףּ-פּצּ-ﮱﯓ-ﱝﱤ-ﴽﵐ-ﶏﶒ-ﷇﷰ-ﷹ︀-️︠-︯︳-︴﹍-﹏ﹱﹳﹷﹹﹻﹽﹿ-ﻼ０-９Ａ-Ｚ＿ａ-ｚ･-ﾾￂ-ￇￊ-ￏￒ-ￗￚ-ￜ𐀀-𐀋𐀍-𐀦𐀨-𐀺𐀼-𐀽𐀿-𐁍𐁐-𐁝𐂀-𐃺𐅀-𐅴𐇽𐊀-𐊜𐊠-𐋐𐋠𐌀-𐌟𐌭-𐍊𐍐-𐍺𐎀-𐎝𐎠-𐏃𐏈-𐏏𐏑-𐏕𐐀-𐒝𐒠-𐒩𐒰-𐓓𐓘-𐓻𐔀-𐔧𐔰-𐕣𐕰-𐕺𐕼-𐖊𐖌-𐖒𐖔-𐖕𐖗-𐖡𐖣-𐖱𐖳-𐖹𐖻-𐖼𐗀-𐗳𐘀-𐜶𐝀-𐝕𐝠-𐝧𐞀-𐞅𐞇-𐞰𐞲-𐞺𐠀-𐠅𐠈𐠊-𐠵𐠷-𐠸𐠼𐠿-𐡕𐡠-𐡶𐢀-𐢞𐣠-𐣲𐣴-𐣵𐤀-𐤕𐤠-𐤹𐥀-𐥙𐦀-𐦷𐦾-𐦿𐨀-𐨃𐨅-𐨆𐨌-𐨓𐨕-𐨗𐨙-𐨵𐨸-𐨿𐨺𐩠-𐩼𐪀-𐪜𐫀-𐫇𐫉-𐫦𐬀-𐬵𐭀-𐭕𐭠-𐭲𐮀-𐮑𐰀-𐱈𐲀-𐲲𐳀-𐳲𐴀-𐴧𐴰-𐴹𐵀-𐵥𐵩-𐵭𐵯-𐶅𐺀-𐺩𐺫-𐺬𐺰-𐺱𐻂-𐻇𐻺-𐼜𐼧𐼰-𐽐𐽰-𐾅𐾰-𐿄𐿠-𐿶𑀀-𑁆𑁦-𑁵𑁿-𑂺𑃂𑃐-𑃨𑃰-𑃹𑄀-𑄴𑄶-𑄿𑅄-𑅇𑅐-𑅳𑅶𑆀-𑇄𑇉-𑇌𑇎-𑇚𑇜𑈀-𑈑𑈓-𑈷𑈾-𑉁𑊀-𑊆𑊈𑊊-𑊍𑊏-𑊝𑊟-𑊨𑊰-𑋪𑋰-𑋹𑌀-𑌃𑌅-𑌌𑌏-𑌐𑌓-𑌨𑌪-𑌰𑌲-𑌳𑌵-𑌹𑌻-𑍄𑍇-𑍈𑍋-𑍍𑍐𑍗𑍝-𑍣𑍦-𑍬𑍰-𑍴𑎀-𑎉𑎋𑎎𑎐-𑎵𑎷-𑏀𑏅𑏅𑎸-𑏊𑏌-𑏓𑏡-𑏢𑐀-𑑊𑑐-𑑙𑑞-𑑡𑒀-𑓅𑓇𑓐-𑓙𑖀-𑖵𑖸-𑗀𑗘-𑗝𑘀-𑙀𑙄𑙐-𑙙𑚀-𑚸𑛀-𑛉𑛐-𑛣𑜀-𑜚𑜝-𑜫𑜰-𑜹𑝀-𑝆𑠀-𑠺𑢠-𑣩𑣿-𑤆𑤉𑤌-𑤓𑤕-𑤖𑤘-𑤵𑤷-𑤸𑤻-𑥃𑥐-𑥙𑦠-𑦧𑦪-𑧗𑧚-𑧡𑧣-𑧤𑨀-𑨾𑩇𑩐-𑪙𑪝𑪰-𑫸𑭠-𑭧𑯀-𑯠𑯰-𑯹𑰀-𑰈𑰊-𑰶𑰸-𑱀𑱐-𑱙𑱲-𑲏𑲒-𑲧𑲩-𑲶𑴀-𑴆𑴈-𑴉𑴋-𑴶𑴺𑴼-𑴽𑴿-𑵇𑵐-𑵙𑵠-𑵥𑵧-𑵨𑵪-𑶎𑶐-𑶑𑶓-𑶘𑶠-𑶩𑶰-𑷛𑷠-𑷩𑻠-𑻶𑼀-𑼐𑼒-𑼺𑼾-𑽂𑽐-𑽚𑾰𒀀-𒎙𒐀-𒑮𒒀-𒕃𒾐-𒿰𓀀-𓐯𓑀-𓑕𓑠-𔏺𔐀-𔙆𖄀-𖄹𖠀-𖨸𖩀-𖩞𖩠-𖩩𖩰-𖪾𖫀-𖫉𖫐-𖫭𖫰-𖫴𖬀-𖬶𖭀-𖭃𖭐-𖭙𖭣-𖭷𖭽-𖮏𖵀-𖵬𖵰-𖵹𖹀-𖹿𖺠-𖺸𖺻-𖻓𖼀-𖽊𖽏-𖾇𖾏-𖾟𖿠-𖿡𖿣-𖿤𖿰-𖿶𗀀-𘳕𘳿-𘴞𘶀-𘷲𚿰-𚿳𚿵-𚿻𚿽-𚿾𛀀-𛄢𛄲𛅐-𛅒𛅕𛅤-𛅧𛅰-𛋻𛰀-𛱪𛱰-𛱼𛲀-𛲈𛲐-𛲙𛲝-𛲞𜳰-𜳹𜼀-𜼭𜼰-𜽆𝅥-𝅩𝅭-𝅲𝅻-𝆂𝆅-𝆋𝆪-𝆭𝉂-𝉄𝐀-𝑔𝑖-𝒜𝒞-𝒟𝒢𝒥-𝒦𝒩-𝒬𝒮-𝒹𝒻𝒽-𝓃𝓅-𝔅𝔇-𝔊𝔍-𝔔𝔖-𝔜𝔞-𝔹𝔻-𝔾𝕀-𝕄𝕆𝕊-𝕐𝕒-𝚥𝚨-𝛀𝛂-𝛚𝛜-𝛺𝛼-𝜔𝜖-𝜴𝜶-𝝎𝝐-𝝮𝝰-𝞈𝞊-𝞨𝞪-𝟂𝟄-𝟋𝟎-𝟿𝨀-𝨶𝨻-𝩬𝩵𝪄𝪛-𝪟𝪡-𝪯𝼀-𝼞𝼥-𝼪𞀀-𞀆𞀈-𞀘𞀛-𞀡𞀣-𞀤𞀦-𞀪𞀰-𞁭𞂏𞄀-𞄬𞄰-𞄽𞅀-𞅉𞅎𞊐-𞊮𞋀-𞋹𞓐-𞓹𞗐-𞗺𞛀-𞛞𞛠-𞛵𞛾-𞛿𞟠-𞟦𞟨-𞟫𞟭-𞟮𞟰-𞟾𞠀-𞣄𞣐-𞣖𞤀-𞥋𞥐-𞥙𞸀-𞸃𞸅-𞸟𞸡-𞸢𞸤𞸧𞸩-𞸲𞸴-𞸷𞸹𞸻𞹂𞹇𞹉𞹋𞹍-𞹏𞹑-𞹒𞹔𞹗𞹙𞹛𞹝𞹟𞹡-𞹢𞹤𞹧-𞹪𞹬-𞹲𞹴-𞹷𞹹-𞹼𞹾𞺀-𞺉𞺋-𞺛𞺡-𞺣𞺥-𞺩𞺫-𞺻🯰-🯹𠀀-𪛟𪜀-𫠝𫠠-𬺭𬺰-𮯠𮯰-𮹝丽-𪘀𰀀-𱍊𱍐-𳑹󠄀-󠇯]++[ \t]*(?:::|:).*?(?=^[ \t]*(?:fn\b|[0-9A-Z_a-zªµ·ºÀ-ÖØ-öø-ˁˆ-ˑˠ-ˤˬˮ̀-ʹͶ-ͷͻ-ͽͿΆ-ΊΌΎ-ΡΣ-ϵϷ-ҁ҃-҇Ҋ-ԯԱ-Ֆՙՠ-ֈ֑-ֽֿׁ-ׂׄ-ׇׅא-תׯ-ײؐ-ؚؠ-٩ٮ-ۓە-ۜ۟-۪ۨ-ۼۿܐ-݊ݍ-ޱ߀-ߵߺ߽ࠀ-࠭ࡀ-࡛ࡠ-ࡪࡰ-ࢇࢉ-࢏ࢗ-ࣣ࣡-ॣ०-९ॱ-ঃঅ-ঌএ-ঐও-নপ-রলশ-হ়-ৄে-ৈো-ৎৗড়-ঢ়য়-ৣ০-ৱৼ৾ਁ-ਃਅ-ਊਏ-ਐਓ-ਨਪ-ਰਲ-ਲ਼ਵ-ਸ਼ਸ-ਹ਼ਾ-ੂੇ-ੈੋ-੍ੑਖ਼-ੜਫ਼੦-ੵઁ-ઃઅ-ઍએ-ઑઓ-નપ-રલ-ળવ-હ઼-ૅે-ૉો-્ૐૠ-ૣ૦-૯ૹ-૿ଁ-ଃଅ-ଌଏ-ଐଓ-ନପ-ରଲ-ଳଵ-ହ଼-ୄେ-ୈୋ-୍୕-ୗଡ଼-ଢ଼ୟ-ୣ୦-୯ୱஂ-ஃஅ-ஊஎ-ஐஒ-கங-சஜஞ-டண-தந-பம-ஹா-ூெ-ைொ-்ௐௗ௦-௯ఀ-ఌఎ-ఐఒ-నప-హ఼-ౄె-ైొ-్ౕ-ౖౘ-ౚ౜-ౝౠ-ౣ౦-౯ಀ-ಃಅ-ಌಎ-ಐಒ-ನಪ-ಳವ-ಹ಼-ೄೆ-ೈೊ-್ೕ-ೖ೜-ೞೠ-ೣ೦-೯ೱ-ೳഀ-ഌഎ-ഐഒ-ൄെ-ൈൊ-ൎൔ-ൗൟ-ൣ൦-൯ൺ-ൿඁ-ඃඅ-ඖක-නඳ-රලව-ෆ්ා-ුූෘ-ෟ෦-෯ෲ-ෳก-ฺเ-๎๐-๙ກ-ຂຄຆ-ຊຌ-ຣລວ-ຽເ-ໄໆ່-໎໐-໙ໜ-ໟༀ༘-༙༠-༩༹༵༷༾-ཇཉ-ཬཱ-྄྆-ྗྙ-ྼ࿆က-၉ၐ-ႝႠ-ჅჇჍა-ჺჼ-ቈቊ-ቍቐ-ቖቘቚ-ቝበ-ኈኊ-ኍነ-ኰኲ-ኵኸ-ኾዀዂ-ዅወ-ዖዘ-ጐጒ-ጕጘ-ፚ፝-፟፩-፱ᎀ-ᎏᎠ-Ᏽᏸ-ᏽᐁ-ᙬᙯ-ᙿᚁ-ᚚᚠ-ᛪᛮ-ᛸᜀ-᜕ᜟ-᜴ᝀ-ᝓᝠ-ᝬᝮ-ᝰᝲ-ᝳក-៓ៗៜ-៝០-៩᠋-᠍᠏-᠙ᠠ-ᡸᢀ-ᢪᢰ-ᣵᤀ-ᤞᤠ-ᤫᤰ-᤻᥆-ᥭᥰ-ᥴᦀ-ᦫᦰ-ᧉ᧐-᧚ᨀ-ᨛᨠ-ᩞ᩠-᩿᩼-᪉᪐-᪙ᪧ᪰-᪽ᪿ-᫝᫠-᫫ᬀ-ᭌ᭐-᭙᭫-᭳ᮀ-᯳ᰀ-᰷᱀-᱉ᱍ-ᱽᲀ-ᲊᲐ-ᲺᲽ-Ჿ᳐-᳔᳒-ᳺᴀ-ἕἘ-Ἕἠ-ὅὈ-Ὅὐ-ὗὙὛὝὟ-ώᾀ-ᾴᾶ-ᾼιῂ-ῄῆ-ῌῐ-ΐῖ-Ίῠ-Ῥῲ-ῴῶ-ῼ‌-‍‿-⁀⁔ⁱⁿₐ-ₜ⃐-⃥⃜⃡-⃰ℂℇℊ-ℓℕ℘-ℝℤΩℨK-ℹℼ-ℿⅅ-ⅉⅎⅠ-ↈⰀ-ⳤⳫ-ⳳⴀ-ⴥⴧⴭⴰ-ⵧⵯ⵿-ⶖⶠ-ⶦⶨ-ⶮⶰ-ⶶⶸ-ⶾⷀ-ⷆⷈ-ⷎⷐ-ⷖⷘ-ⷞⷠ-ⷿ々-〇〡-〯〱-〵〸-〼ぁ-ゖ゙-゚ゝ-ゟァ-ヿㄅ-ㄯㄱ-ㆎㆠ-ㆿㇰ-ㇿ㐀-䶿一-ꒌꓐ-ꓽꔀ-ꘌꘐ-ꘫꙀ-꙯ꙴ-꙽ꙿ-꛱ꜗ-ꜟꜢ-ꞈꞋ-Ƛ꟱-ꠧ꠬ꡀ-ꡳꢀ-ꣅ꣐-꣙꣠-ꣷꣻꣽ-꤭ꤰ-꥓ꥠ-ꥼꦀ-꧀ꧏ-꧙ꧠ-ꧾꨀ-ꨶꩀ-ꩍ꩐-꩙ꩠ-ꩶꩺ-ꫂꫛ-ꫝꫠ-ꫯꫲ-꫶ꬁ-ꬆꬉ-ꬎꬑ-ꬖꬠ-ꬦꬨ-ꬮꬰ-ꭚꭜ-ꭩꭰ-ꯪ꯬-꯭꯰-꯹가-힣ힰ-ퟆퟋ-ퟻ豈-舘並-龎ﬀ-ﬆﬓ-ﬗיִ-ﬨשׁ-זּטּ-לּמּנּ-סּףּ-פּצּ-ﮱﯓ-ﱝﱤ-ﴽﵐ-ﶏﶒ-ﷇﷰ-ﷹ︀-️︠-︯︳-︴﹍-﹏ﹱﹳﹷﹹﹻﹽﹿ-ﻼ０-９Ａ-Ｚ＿ａ-ｚ･-ﾾￂ-ￇￊ-ￏￒ-ￗￚ-ￜ𐀀-𐀋𐀍-𐀦𐀨-𐀺𐀼-𐀽𐀿-𐁍𐁐-𐁝𐂀-𐃺𐅀-𐅴𐇽𐊀-𐊜𐊠-𐋐𐋠𐌀-𐌟𐌭-𐍊𐍐-𐍺𐎀-𐎝𐎠-𐏃𐏈-𐏏𐏑-𐏕𐐀-𐒝𐒠-𐒩𐒰-𐓓𐓘-𐓻𐔀-𐔧𐔰-𐕣𐕰-𐕺𐕼-𐖊𐖌-𐖒𐖔-𐖕𐖗-𐖡𐖣-𐖱𐖳-𐖹𐖻-𐖼𐗀-𐗳𐘀-𐜶𐝀-𐝕𐝠-𐝧𐞀-𐞅𐞇-𐞰𐞲-𐞺𐠀-𐠅𐠈𐠊-𐠵𐠷-𐠸𐠼𐠿-𐡕𐡠-𐡶𐢀-𐢞𐣠-𐣲𐣴-𐣵𐤀-𐤕𐤠-𐤹𐥀-𐥙𐦀-𐦷𐦾-𐦿𐨀-𐨃𐨅-𐨆𐨌-𐨓𐨕-𐨗𐨙-𐨵𐨸-𐨿𐨺𐩠-𐩼𐪀-𐪜𐫀-𐫇𐫉-𐫦𐬀-𐬵𐭀-𐭕𐭠-𐭲𐮀-𐮑𐰀-𐱈𐲀-𐲲𐳀-𐳲𐴀-𐴧𐴰-𐴹𐵀-𐵥𐵩-𐵭𐵯-𐶅𐺀-𐺩𐺫-𐺬𐺰-𐺱𐻂-𐻇𐻺-𐼜𐼧𐼰-𐽐𐽰-𐾅𐾰-𐿄𐿠-𐿶𑀀-𑁆𑁦-𑁵𑁿-𑂺𑃂𑃐-𑃨𑃰-𑃹𑄀-𑄴𑄶-𑄿𑅄-𑅇𑅐-𑅳𑅶𑆀-𑇄𑇉-𑇌𑇎-𑇚𑇜𑈀-𑈑𑈓-𑈷𑈾-𑉁𑊀-𑊆𑊈𑊊-𑊍𑊏-𑊝𑊟-𑊨𑊰-𑋪𑋰-𑋹𑌀-𑌃𑌅-𑌌𑌏-𑌐𑌓-𑌨𑌪-𑌰𑌲-𑌳𑌵-𑌹𑌻-𑍄𑍇-𑍈𑍋-𑍍𑍐𑍗𑍝-𑍣𑍦-𑍬𑍰-𑍴𑎀-𑎉𑎋𑎎𑎐-𑎵𑎷-𑏀𑏅𑏅𑎸-𑏊𑏌-𑏓𑏡-𑏢𑐀-𑑊𑑐-𑑙𑑞-𑑡𑒀-𑓅𑓇𑓐-𑓙𑖀-𑖵𑖸-𑗀𑗘-𑗝𑘀-𑙀𑙄𑙐-𑙙𑚀-𑚸𑛀-𑛉𑛐-𑛣𑜀-𑜚𑜝-𑜫𑜰-𑜹𑝀-𑝆𑠀-𑠺𑢠-𑣩𑣿-𑤆𑤉𑤌-𑤓𑤕-𑤖𑤘-𑤵𑤷-𑤸𑤻-𑥃𑥐-𑥙𑦠-𑦧𑦪-𑧗𑧚-𑧡𑧣-𑧤𑨀-𑨾𑩇𑩐-𑪙𑪝𑪰-𑫸𑭠-𑭧𑯀-𑯠𑯰-𑯹𑰀-𑰈𑰊-𑰶𑰸-𑱀𑱐-𑱙𑱲-𑲏𑲒-𑲧𑲩-𑲶𑴀-𑴆𑴈-𑴉𑴋-𑴶𑴺𑴼-𑴽𑴿-𑵇𑵐-𑵙𑵠-𑵥𑵧-𑵨𑵪-𑶎𑶐-𑶑𑶓-𑶘𑶠-𑶩𑶰-𑷛𑷠-𑷩𑻠-𑻶𑼀-𑼐𑼒-𑼺𑼾-𑽂𑽐-𑽚𑾰𒀀-𒎙𒐀-𒑮𒒀-𒕃𒾐-𒿰𓀀-𓐯𓑀-𓑕𓑠-𔏺𔐀-𔙆𖄀-𖄹𖠀-𖨸𖩀-𖩞𖩠-𖩩𖩰-𖪾𖫀-𖫉𖫐-𖫭𖫰-𖫴𖬀-𖬶𖭀-𖭃𖭐-𖭙𖭣-𖭷𖭽-𖮏𖵀-𖵬𖵰-𖵹𖹀-𖹿𖺠-𖺸𖺻-𖻓𖼀-𖽊𖽏-𖾇𖾏-𖾟𖿠-𖿡𖿣-𖿤𖿰-𖿶𗀀-𘳕𘳿-𘴞𘶀-𘷲𚿰-𚿳𚿵-𚿻𚿽-𚿾𛀀-𛄢𛄲𛅐-𛅒𛅕𛅤-𛅧𛅰-𛋻𛰀-𛱪𛱰-𛱼𛲀-𛲈𛲐-𛲙𛲝-𛲞𜳰-𜳹𜼀-𜼭𜼰-𜽆𝅥-𝅩𝅭-𝅲𝅻-𝆂𝆅-𝆋𝆪-𝆭𝉂-𝉄𝐀-𝑔𝑖-𝒜𝒞-𝒟𝒢𝒥-𝒦𝒩-𝒬𝒮-𝒹𝒻𝒽-𝓃𝓅-𝔅𝔇-𝔊𝔍-𝔔𝔖-𝔜𝔞-𝔹𝔻-𝔾𝕀-𝕄𝕆𝕊-𝕐𝕒-𝚥𝚨-𝛀𝛂-𝛚𝛜-𝛺𝛼-𝜔𝜖-𝜴𝜶-𝝎𝝐-𝝮𝝰-𝞈𝞊-𝞨𝞪-𝟂𝟄-𝟋𝟎-𝟿𝨀-𝨶𝨻-𝩬𝩵𝪄𝪛-𝪟𝪡-𝪯𝼀-𝼞𝼥-𝼪𞀀-𞀆𞀈-𞀘𞀛-𞀡𞀣-𞀤𞀦-𞀪𞀰-𞁭𞂏𞄀-𞄬𞄰-𞄽𞅀-𞅉𞅎𞊐-𞊮𞋀-𞋹𞓐-𞓹𞗐-𞗺𞛀-𞛞𞛠-𞛵𞛾-𞛿𞟠-𞟦𞟨-𞟫𞟭-𞟮𞟰-𞟾𞠀-𞣄𞣐-𞣖𞤀-𞥋𞥐-𞥙𞸀-𞸃𞸅-𞸟𞸡-𞸢𞸤𞸧𞸩-𞸲𞸴-𞸷𞸹𞸻𞹂𞹇𞹉𞹋𞹍-𞹏𞹑-𞹒𞹔𞹗𞹙𞹛𞹝𞹟𞹡-𞹢𞹤𞹧-𞹪𞹬-𞹲𞹴-𞹷𞹹-𞹼𞹾𞺀-𞺉𞺋-𞺛𞺡-𞺣𞺥-𞺩𞺫-𞺻🯰-🯹𠀀-𪛟𪜀-𫠝𫠠-𬺭𬺰-𮯠𮯰-𮹝丽-𪘀𰀀-𱍊𱍐-𳑹󠄀-󠇯]++[ \t]*(?:::|:))|(?![\s\S]))/
 I.return_undef()
