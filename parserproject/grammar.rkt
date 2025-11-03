#lang brag
;; program
;;The Brag grammar describes the language's syntactic rules.
;;This section explains the structure of correct programs, statements, and expressions, as well as how lexer tokens combine to form meaningful parse trees.
;;A program is a set of statements. Brag automatically assumes EOF (end-of-file) at the end.
program : stmt_list

;; A stmt_list can have zero or more statements, each represented by stmt_item.
stmt_list : stmt_item* 

;;  A statement may optionally be followed by a semicolon (;)
;; to indicate multiple statements on the same physical line.
stmt_item : stmt [SEMICOLON]

;; This language defines its valid statements, each of which corresponds to a certain concept such as assignment, input/output, or control flow.
stmt : assign_stmt
     | read_stmt
     | print_stmt
     | if_stmt
     | while_stmt
     | compound_stmt

;; A compound statement allows grouping multiple statements
;; within braces { ... } to form a block
compound_stmt : "{" stmt_list "}"

;; Assigns the result of an expression to a variable.
;; Example:  X := A + 2
assign_stmt : ID ":=" expr

;; read_stmt  - reads a value into a variable
;; print_stmt - prints the result of an expression
read_stmt  : "read" ID

;; print_stmt: print expr
print_stmt : "print" expr

;; if_stmt: if expr then begin stmt_list end [else begin stmt_list end]
if_stmt : "if" expr "then" "begin" stmt_list "end" [else_part]
else_part : "else" "begin" stmt_list "end"

;; while_stmt: while expr begin stmt_list end
while_stmt : "while" expr "begin" stmt_list "end"

;; Expressions with comparison at top level
expr : comparison

;; comparison: handles comparison operators
comparison : sum [comp_op sum]

;; sum: + and - operators
sum  : sum "+" term | sum "-" term | term

;; term: * and / operators
term : term "*" factor | term "/" factor | factor

;; factor: unary operators, atomic expressions
factor : "-" factor 
       | "+" factor 
       | ID 
       | NUM 
       | "(" expr ")"

;; Comparison operators
comp_op : "=" | "<>" | ">" | "<" | ">=" | "<="

;; Terminals
ID  : IDENTIFIER
NUM : NUMBER
SEMICOLON : ";"

