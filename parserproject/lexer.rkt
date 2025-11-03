#lang racket
(require br-parser-tools/lex
         brag/support)
(provide make-tokenizer)


;;This file specifies the lexical analyzer (tokenizer) used by the Brag parser.
;;It checks and turns source input into tokens like keywords, IDs, and integers.
;; ------------------------------------------------------------
;; Character definitions
;;Character Definitions (Lexer Abbreviations)
;; These simplify the major lexer rules listed below.   Each abbreviation represents a collection or pattern of characters.
(define-lex-abbrev digit (:or "0" "1" "2" "3" "4" "5" "6" "7" "8" "9"))
(define-lex-abbrev nonzero (:or "1" "2" "3" "4" "5" "6" "7" "8" "9"))
(define-lex-abbrev letter (:or (:/ "a" "z") (:/ "A" "Z")))
(define-lex-abbrev alphanum (:or letter digit))
(define-lex-abbrev id-char (:or alphanum "-" "_"))

;; ------------------------------------------------------------
;; Flags for expression tracking
;;This is used to indicate whether we are presently parsing within a
;; expression (e.g., between parentheses).
;; lexer detects unlawful newlines within expressions, which are not allowed in the grammar.
(define inside-expr? #f)

;; ------------------------------------------------------------
;; Custom comment handler to detect nested /* ... */ comments
;; ------------------------------------------------------------
(define (handle-comment lexeme)
  (define comment-text lexeme)
  (if (regexp-match #rx"/\\*" (substring comment-text 2 (- (string-length comment-text) 2)))
      (error 'lexer "Improperly closed comment (multiple closes)")
      (token 'COMMENT comment-text #:skip? #t)))

;; ------------------------------------------------------------
;; Tokenizer definition
;;The make-tokenizer function receives characters from the input port and generates tokens for the parser.
;;It defines the language's lexical rules as follows.
(define (make-tokenizer input-port)
  (port-count-lines! input-port)
  (define lexer
    (lexer-src-pos
     [(eof) (void)]

     ;;  Comments
     [(from/to "/*" "*/") (handle-comment lexeme)]
     ["/*" (error 'lexer "Unclosed comment: missing closing '*/'")]


     ["\n"
      (begin
        (when inside-expr?
          (error 'lexer
                 (format "expression cannot cross line break (line ~a)"
                         (line lexeme-start))))
        (token 'NEWLINE lexeme #:skip? #t))]

     ;;  Keywords 
     ["if" (token 'if lexeme)]
     ["then" (token 'then lexeme)]
     ["else" (token 'else lexeme)]
     ["begin" (token 'begin lexeme)]
     ["end" (token 'end lexeme)]
     ["while" (token 'while lexeme)]
     ["read" (token 'read lexeme)]
     ["print" (token 'print lexeme)]

     ;;  Operators
     [":=" (token ":=" lexeme)]
     [">=" (token ">=" lexeme)]
     ["<=" (token "<=" lexeme)]
     ["<>" (token "<>" lexeme)]
     ["+" (token "+" lexeme)]
     ["-" (token "-" lexeme)]
     ["*" (token "*" lexeme)]
     ["/" (token "/" lexeme)]
     ["=" (token "=" lexeme)]
     [">" (token ">" lexeme)]
     ["<" (token "<" lexeme)]

     ;; Parentheses and semicolons
     ["(" (begin (set! inside-expr? #t)
                 (token "(" lexeme))]
     [")" (begin (set! inside-expr? #f)
                 (token ")" lexeme))]
     ["{" (token "{" lexeme)]
     ["}" (token "}" lexeme)]
     [";" (token ";" lexeme)]

     ;; Numbers
     [(:: (:+ digit) "." (:+ digit))
      (token 'NUMBER (string->number lexeme))]
     [(:: nonzero (:* digit))
      (token 'NUMBER (string->number lexeme))]
     ["0" (token 'NUMBER 0)]

     ;;Identifiers 
     [(:: letter (:* id-char))
      (token 'IDENTIFIER lexeme)]

     ;;  Whitespace 
     [(:+ (char-set " \t\r")) (token 'WHITESPACE lexeme #:skip? #t)]

     ;;  Unknown characters
     [any-char (error 'lexer (format "Unknown token: ~a" lexeme))]))

  (λ () (lexer input-port)))

