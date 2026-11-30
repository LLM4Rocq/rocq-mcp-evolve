(* Emits [rocq_compat.ml] for the rocq-runtime this is linked against. *)

let major, minor =
  try Scanf.sscanf Coq_config.version "%d.%d" (fun a b -> (a, b))
  with _ -> (max_int, 0) (* unparsable (e.g. a dev build): assume newest *)

let () =
  Printf.printf "(* generated for rocq-runtime %s by gen_compat.ml *)\n\n"
    Coq_config.version;
  (* Rocq 9.3 moved [pr_open_subgoals] from [Printer] to [Vernacgoal]. *)
  if (major, minor) >= (9, 3) then
    print_string "let pr_open_subgoals p = Vernacgoal.pr_open_subgoals p\n"
  else print_string "let pr_open_subgoals p = Printer.pr_open_subgoals p\n"
