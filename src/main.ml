open Lang
(*Referred to: https://stackoverflow.com/questions/5774934/how-do-i-read-in-lines-from-a-text-file-in-ocaml*)
let parse_file filename =
  let channel = open_in filename in
  let lexbuf = Lexing.from_channel channel in
  let ast = Parser.prog Lexer.read lexbuf in
  close_in channel;
  ast

  let run filename =
  try
  let ast = parse_file filename in
  match type_of_expr (empty_context, ast) with
  | None -> print_endline("Invalid expression")
  | Some t ->
      let result = multistep ast in
        if is_val result then
          print_endline (string_of_expr result)
        else
          print_endline "Evaluation error"
    
 (*My error handling isn't intuitive enough. The docs from OCaml (https://ocaml.org/manual/5.3/api/Stdlib.html)
  have more options like Divide by Zero, etc that we can add.
  I just added a few because I needed something at the end of the try...with block. *)
  with
  | Sys_error message -> print_endline ("File error: " ^ message)
  | Parser.Error -> print_endline "Syntax error"
  | Failure message -> print_endline ("Error: " ^ message)
