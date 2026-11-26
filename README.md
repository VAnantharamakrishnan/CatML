# Assignment 8, CS3250

(Completed; Refer to the end): Update this README and fill out the reflection questions.

This repository contains a (template) implementation of CatML, an ML variant used at UVM for CS3250.

## Building this repository with `dune`

This repository can be built with [`dune`](https://github.com/ocaml/dune), a build system for OCaml projects. It helps manage linking when your project is made up of multiple `.ml` files.

### Install `dune`

Check if dune is already installed via the following terminal command:

```
$ dune --version
```

If the command is not found, you can install it via `opam` [(detailed instructions)](https://dune.readthedocs.io/en/latest/howto/install-dune.html).

```
$ opam install dune
$ eval $(opam config env)
$ dune --version
```

### Build the project

With `dune` installed, you can build the project by running `dune build` from the command line.

```
$ dune build
```

You can also access the project modules by running `dune utop`, which will build the project and then open the `utop` toplevel. Different files (such as `src/lang.ml`) correspond to OCaml modules, and data structures (such as the `Var` constructor in the CatML AST) can be accessed via `CatML.Lang.Bool`, where `CatML` is the overall name of the project.

### Structure of the repository

```
- <root>
  - dune-project
  - src
    - dune
    - lang.ml
    - lexer.mll
    - parser.mly
    - main.ml
  - examples
    - example.catml
    - factorial.catml
  - test.catml
```

The `dune-project` plaintext file at the top level tells dune how to build your project. The file `src/dune` tells dune the name of the library (`CatML`) and the fact that we have a ocamllex file `lexer.mll` and a menhir parser specification file `parser.mly` in the `src` subdirectory.

```
(library (name CatML))
(menhir (modules parser))
(ocamllex lexer)
```

The files in the `src` directory include:

- `lang.ml`: The main definition of the CatML language, including syntax, evaluation, and type checking
- `lexer.mll`: The specification of the lexer used by ocamllex
- `parser.mly`: The specification of the parser used by menhir
- `main.ml`: Demonstration of how to access the lexer and parser generated from the above files

In the `examples` directory I have included two sample CatML programs. You should write your own additional CatML programs to test your work.

## Other Resources

1. Parsing and lexing generators in OCaml, [OCaml Programming, Correct + Efficient + Beautiful](https://cs3110.github.io/textbook/chapters/interp/parsing.html)
2. Parsing with OCamllex and Menhir, [Real World OCaml](https://dev.realworldocaml.org/parsing-with-ocamllex-and-menhir.html)
3. [Dune build system reference](https://github.com/ocaml/dune)

## How to interact with a CatML program

On utop with dune utop src, then use CatML.Main.run "path_to_your_file.catml"
Returns the evaluation result (if possible).

# Reflection Questions

1. If you worked as a group, list all the group members.

I worked alone. However, I did speak to Grayson on how to allow the parser to recognize the type passed to functions and fixpoints.

2. Did you use generative AI to assist you in implementing this project? If so, briefly explain how you used it and for which components.

I used Gen AI twice.
i) To help debug issues with utop -> I wasn't sure how to run a CatML file on utop. Googling the solution initially did not help.
ii) I was also a bit confused on how to use utop to call the type checker WITHOUT printing. The instructions for the assignment say you can call CatML.Lang.Bool for example where Lang is the lang.ml module name we've defined. I used Gen AI to understand how to call type_of_expr using utop to do the following:
```
let ast = CatML.Main.parse_file "examples/example.catml";;
val ast : CatML.Lang.expr =
  CatML.Lang.Let ("x", CatML.Lang.Int 5,
   CatML.Lang.Let ("y", CatML.Lang.Int 100,
    CatML.Lang.Plus (CatML.Lang.Var "x", CatML.Lang.Var "y")))

 CatML.Lang.type_of_expr (CatML.Lang.empty_context, ast);;
- : CatML.Lang.arith_type option = Some CatML.Lang.INT
```
(In hindsight I think I would've been able to figure this out on my own!)

3. Did you make any design decisions that we should know about?

All functions and fixpoints require annotations. For example, the factorial.catml program has been modified to: 
```
Let fact = Fix f. x : Int : Int ->
    If x = 0 Then 1
    Else x * f (x + -1)

In fact 5
```
It now throws an error without annotations. I also had some trouble removing ambiguity when assigning precedence for function definitions that use tau1 -> tau2 -> tau3. In order to do (tau1 -> tau2) -> tau3, we require parentheses (because ARROW has right associativity). I added a rule in the parser for this:
```
| LPAREN; t = tau; RPAREN
  { t }
```

4. Did you implement any of the extra credit features? Briefly summarize your work.

I have a very unintuitive error handling code written in the main.ml file. The docs recommend using try...with and so to complete the 'with' block I added a case for invalid paths, parsing errors and a third case for all other errors. 

5. Any feedback on the structure of this assignment?

It was fun :)
