
%{
open Lang
%}

%token <int> INT
%token <string> ID

%token TRUE
%token FALSE
%token TIMES
%token PLUS
%token EQUALS
%token AND
%token OR
%token NOT
%token LPAREN
%token RPAREN
%token COMMA
%token DOT
%token LET
%token IN
%token IF
%token THEN
%token ELSE
%token FIRST
%token SECOND
%token FUN
%token FIX
%token COLON
%token ARROW
%token TYPE_INT
%token TYPE_BOOL
%token EOF

%right ARROW
%left TIMES

%start <Lang.expr> prog

%%

prog:
  | e = expr; EOF { e }
  ;

expr:
  | e = orexpr { e }
  | LET; x = ID; EQUALS; e1 = expr; IN; e2 = expr
    {Let (x, e1, e2)}
  | IF; e1 = expr; THEN; e2 = expr; ELSE; e3 = expr
    {If (e1, e2, e3)}
  | FUN; LPAREN; x = ID; COLON; t = tau;
    RPAREN; ARROW; e = expr
    {Fun (x, t, e)}
  | FIX; f = ID; DOT; x = ID; COLON;
    t1 = tau; COLON; t2 = tau; ARROW; e = expr
    {Fix (f, x, t1, t2, e)}
  ;

orexpr:
  | e = andexpr { e }
  | e1 = orexpr; OR; e2 = andexpr
    {Or (e1, e2)}
  ;

andexpr:
  | e = equalexpr { e }
  | e1 = andexpr; AND; e2 = equalexpr
    {And (e1, e2)}
  ;

equalexpr:
  | e = sumexpr { e }
  | e1 = equalexpr; EQUALS; e2 = sumexpr
    {Equal (e1, e2)}
  ;

sumexpr:
  | e = prodexpr { e }
  | e1 = sumexpr; PLUS; e2 = prodexpr
    {Plus (e1, e2)}
  ;

prodexpr:
  | e = appexpr { e }
  | e1 = prodexpr; TIMES; e2 = appexpr
    {Mult (e1, e2)}
  ;

appexpr:
  | e = neutral { e }
  | e1 = appexpr; e2 = neutral
    {App (e1, e2)}
  ;

neutral:
  | i = INT { Int i }
  | x = ID { Var x }
  | TRUE { Bool true }
  | FALSE { Bool false }
  | LPAREN; e = expr; RPAREN
    { e }
  | LPAREN; e1 = expr; COMMA; e2 = expr; RPAREN
    { Pair (e1, e2) }
  | NOT; e = neutral
    { Not e }
  | FIRST; e = neutral
    { First e }
  | SECOND; e = neutral
    { Second e }
  ;

(* To handle the different types for functions. i.e.
 i) tau = Int/Bool
 ii) tau = t * t
 iii) tau = (t)
 iv) tau = t -> t *)

tau:
  | TYPE_INT { Lang.INT }
  | TYPE_BOOL { Lang.BOOL }
  | LPAREN; t = tau; RPAREN
    { t } (*Added this to remove ambiguity when using tau -> tau -> tau*)
  | t1 = tau; TIMES; t2 = tau
    { Lang.PAIR (t1, t2) }
  | t1 = tau; ARROW; t2 = tau
    { Lang.ARROW (t1, t2) }
  ;

