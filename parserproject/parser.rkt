#lang racket
(require "grammar.rkt"
         "lexer.rkt"
         brag/support)

(provide parse)

(define (parse input-file)
  (define source (port->string (open-input-file input-file) #:close? #t))
  (with-handlers ([exn:fail?
                   (lambda (e)
                     (displayln "Reject")
                     (displayln (exn-message e))
                     #f)])
    (define parse-tree
      (parse-to-datum (apply-tokenizer-maker make-tokenizer source)))
    (displayln "Accept")
    parse-tree))




;;(parse "bad-comment-1.txt")
;;(parse "bad-comment-2.txt")
;;(parse "correct01.txt")
;;(parse "correct02.txt")
;;(parse "correct03.txt")
;;(parse "correct04.txt")
;;(parse "line-break-midstatement.txt")
;;(parse "Mismatched-end.txt")

;;(parse "Mismatched-parens.txt")
;;(parse "scientific-notation.txt")



