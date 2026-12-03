;; extends

; IntelliJ 流の `// language=xxx` コメント直後の文字列を injection する。postgresql は sql として扱う
; string_content は `"` などで分割されるため、string_literal 全体から引用符を offset で外して注入する

;; sql (""")
(
  (line_comment) @_c
  .
  [
    (property_declaration
      [
        (string_literal) @injection.content
        (call_expression
          (navigation_expression
            (string_literal) @injection.content))
      ])
    (call_expression
      (call_suffix
        (value_arguments
          (value_argument
            (string_literal) @injection.content))))
  ]
  (#lua-match? @_c "^//%s*language=[Ss][Qq][Ll]%s*$")
  (#lua-match? @injection.content "^\"\"\"")
  (#set! injection.language "sql")
  (#set! injection.include-children)
  (#offset! @injection.content 0 3 0 -3))

;; sql (")
(
  (line_comment) @_c
  .
  [
    (property_declaration
      [
        (string_literal) @injection.content
        (call_expression
          (navigation_expression
            (string_literal) @injection.content))
      ])
    (call_expression
      (call_suffix
        (value_arguments
          (value_argument
            (string_literal) @injection.content))))
  ]
  (#lua-match? @_c "^//%s*language=[Ss][Qq][Ll]%s*$")
  (#lua-match? @injection.content "^\"[^\"]")
  (#set! injection.language "sql")
  (#set! injection.include-children)
  (#offset! @injection.content 0 1 0 -1))

;; postgresql (""")
(
  (line_comment) @_c
  .
  [
    (property_declaration
      [
        (string_literal) @injection.content
        (call_expression
          (navigation_expression
            (string_literal) @injection.content))
      ])
    (call_expression
      (call_suffix
        (value_arguments
          (value_argument
            (string_literal) @injection.content))))
  ]
  (#lua-match? @_c "^//%s*language=[Pp][Oo][Ss][Tt][Gg][Rr][Ee][Ss][Qq][Ll]%s*$")
  (#lua-match? @injection.content "^\"\"\"")
  (#set! injection.language "sql")
  (#set! injection.include-children)
  (#offset! @injection.content 0 3 0 -3))

;; postgresql (")
(
  (line_comment) @_c
  .
  [
    (property_declaration
      [
        (string_literal) @injection.content
        (call_expression
          (navigation_expression
            (string_literal) @injection.content))
      ])
    (call_expression
      (call_suffix
        (value_arguments
          (value_argument
            (string_literal) @injection.content))))
  ]
  (#lua-match? @_c "^//%s*language=[Pp][Oo][Ss][Tt][Gg][Rr][Ee][Ss][Qq][Ll]%s*$")
  (#lua-match? @injection.content "^\"[^\"]")
  (#set! injection.language "sql")
  (#set! injection.include-children)
  (#offset! @injection.content 0 1 0 -1))

;; json (""")
(
  (line_comment) @_c
  .
  [
    (property_declaration
      [
        (string_literal) @injection.content
        (call_expression
          (navigation_expression
            (string_literal) @injection.content))
      ])
    (call_expression
      (call_suffix
        (value_arguments
          (value_argument
            (string_literal) @injection.content))))
  ]
  (#lua-match? @_c "^//%s*language=[Jj][Ss][Oo][Nn]%s*$")
  (#lua-match? @injection.content "^\"\"\"")
  (#set! injection.language "json")
  (#set! injection.include-children)
  (#offset! @injection.content 0 3 0 -3))

;; json (")
(
  (line_comment) @_c
  .
  [
    (property_declaration
      [
        (string_literal) @injection.content
        (call_expression
          (navigation_expression
            (string_literal) @injection.content))
      ])
    (call_expression
      (call_suffix
        (value_arguments
          (value_argument
            (string_literal) @injection.content))))
  ]
  (#lua-match? @_c "^//%s*language=[Jj][Ss][Oo][Nn]%s*$")
  (#lua-match? @injection.content "^\"[^\"]")
  (#set! injection.language "json")
  (#set! injection.include-children)
  (#offset! @injection.content 0 1 0 -1))

;; yaml (""")
(
  (line_comment) @_c
  .
  [
    (property_declaration
      [
        (string_literal) @injection.content
        (call_expression
          (navigation_expression
            (string_literal) @injection.content))
      ])
    (call_expression
      (call_suffix
        (value_arguments
          (value_argument
            (string_literal) @injection.content))))
  ]
  (#lua-match? @_c "^//%s*language=[Yy][Aa][Mm][Ll]%s*$")
  (#lua-match? @injection.content "^\"\"\"")
  (#set! injection.language "yaml")
  (#set! injection.include-children)
  (#offset! @injection.content 0 3 0 -3))

;; yaml (")
(
  (line_comment) @_c
  .
  [
    (property_declaration
      [
        (string_literal) @injection.content
        (call_expression
          (navigation_expression
            (string_literal) @injection.content))
      ])
    (call_expression
      (call_suffix
        (value_arguments
          (value_argument
            (string_literal) @injection.content))))
  ]
  (#lua-match? @_c "^//%s*language=[Yy][Aa][Mm][Ll]%s*$")
  (#lua-match? @injection.content "^\"[^\"]")
  (#set! injection.language "yaml")
  (#set! injection.include-children)
  (#offset! @injection.content 0 1 0 -1))

;; csv (""")
(
  (line_comment) @_c
  .
  [
    (property_declaration
      [
        (string_literal) @injection.content
        (call_expression
          (navigation_expression
            (string_literal) @injection.content))
      ])
    (call_expression
      (call_suffix
        (value_arguments
          (value_argument
            (string_literal) @injection.content))))
  ]
  (#lua-match? @_c "^//%s*language=[Cc][Ss][Vv]%s*$")
  (#lua-match? @injection.content "^\"\"\"")
  (#set! injection.language "csv")
  (#set! injection.include-children)
  (#offset! @injection.content 0 3 0 -3))

;; csv (")
(
  (line_comment) @_c
  .
  [
    (property_declaration
      [
        (string_literal) @injection.content
        (call_expression
          (navigation_expression
            (string_literal) @injection.content))
      ])
    (call_expression
      (call_suffix
        (value_arguments
          (value_argument
            (string_literal) @injection.content))))
  ]
  (#lua-match? @_c "^//%s*language=[Cc][Ss][Vv]%s*$")
  (#lua-match? @injection.content "^\"[^\"]")
  (#set! injection.language "csv")
  (#set! injection.include-children)
  (#offset! @injection.content 0 1 0 -1))
