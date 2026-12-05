;; extends

; sqlx の SQL と serde_json::from_str の JSON を、関数名・マクロ名を目印に注入する
; 通常の文字列は `\` の行継続などで string_content が分割されるため、引用符を offset で外して string_literal 全体を注入する

;; sqlx の関数: sqlx::query("...") / query_as / query_scalar / raw_sql
(call_expression
  function: [
    (scoped_identifier
      path: (identifier) @_path
      name: (identifier) @_name)
    (generic_function
      function: (scoped_identifier
        path: (identifier) @_path
        name: (identifier) @_name))
  ]
  arguments: (arguments
    .
    (string_literal) @injection.content)
  (#eq? @_path "sqlx")
  (#any-of? @_name "query" "query_as" "query_scalar" "raw_sql")
  (#set! injection.language "sql")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.include-children))

(call_expression
  function: [
    (scoped_identifier
      path: (identifier) @_path
      name: (identifier) @_name)
    (generic_function
      function: (scoped_identifier
        path: (identifier) @_path
        name: (identifier) @_name))
  ]
  arguments: (arguments
    .
    (raw_string_literal
          (string_content) @injection.content))
  (#eq? @_path "sqlx")
  (#any-of? @_name "query" "query_as" "query_scalar" "raw_sql")
  (#set! injection.language "sql"))

;; sqlx のマクロ: SQL が第1引数 (query! / query_scalar!)
(macro_invocation
  macro: (scoped_identifier
    path: (identifier) @_path
    name: (identifier) @_name)
  (token_tree
    .
    (string_literal) @injection.content)
  (#eq? @_path "sqlx")
  (#any-of? @_name "query" "query_scalar")
  (#set! injection.language "sql")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.include-children))

(macro_invocation
  macro: (scoped_identifier
    path: (identifier) @_path
    name: (identifier) @_name)
  (token_tree
    .
    (raw_string_literal
          (string_content) @injection.content))
  (#eq? @_path "sqlx")
  (#any-of? @_name "query" "query_scalar")
  (#set! injection.language "sql")
  )

;; sqlx のマクロ: SQL が第2引数 (query_as!)
(macro_invocation
  macro: (scoped_identifier
    path: (identifier) @_path
    name: (identifier) @_name)
  (token_tree
    (_) . "," .
    (string_literal) @injection.content)
  (#eq? @_path "sqlx")
  (#any-of? @_name "query_as")
  (#set! injection.language "sql")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.include-children))

(macro_invocation
  macro: (scoped_identifier
    path: (identifier) @_path
    name: (identifier) @_name)
  (token_tree
    (_) . "," .
    (raw_string_literal
          (string_content) @injection.content))
  (#eq? @_path "sqlx")
  (#any-of? @_name "query_as")
  (#set! injection.language "sql")
  )

;; serde_json::from_str("...")
(call_expression
  function: [
    (scoped_identifier
      path: (identifier) @_path
      name: (identifier) @_name)
    (generic_function
      function: (scoped_identifier
        path: (identifier) @_path
        name: (identifier) @_name))
  ]
  arguments: (arguments
    .
    (string_literal) @injection.content)
  (#eq? @_path "serde_json")
  (#any-of? @_name "from_str")
  (#set! injection.language "json")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.include-children))

(call_expression
  function: [
    (scoped_identifier
      path: (identifier) @_path
      name: (identifier) @_name)
    (generic_function
      function: (scoped_identifier
        path: (identifier) @_path
        name: (identifier) @_name))
  ]
  arguments: (arguments
    .
    (raw_string_literal
          (string_content) @injection.content))
  (#eq? @_path "serde_json")
  (#any-of? @_name "from_str")
  (#set! injection.language "json"))
