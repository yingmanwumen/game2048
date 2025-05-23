(** Main game loop for 2048 *)

(** Terminal raw mode setup *)
let setup_raw_mode () =
  let term = Unix.tcgetattr Unix.stdin in
  let raw_term = { term with
    Unix.c_icanon = false;  (* Disable canonical mode *)
    Unix.c_echo = false;    (* Don't echo input *)
    Unix.c_vmin = 1;        (* Return after one char *)
    Unix.c_vtime = 0;       (* No timeout *)
    Unix.c_isig = false;    (* Disable signals *)
    Unix.c_ixon = false;    (* Disable start/stop output control *)
    Unix.c_icrnl = false;   (* Disable CR to NL mapping *)
  } in
  at_exit (fun () -> Unix.tcsetattr Unix.stdin Unix.TCSAFLUSH term);
  Unix.tcsetattr Unix.stdin Unix.TCSAFLUSH raw_term;
  term

(** Restore terminal mode *)
let restore_terminal_mode term =
  Unix.tcsetattr Unix.stdin Unix.TCSAFLUSH term

(** Read a single character *)
let read_char () =
  let buf = Bytes.create 1 in
  let _ = Unix.read Unix.stdin buf 0 1 in
  Bytes.get buf 0

(** Skip escape sequence *)
let skip_escape_sequence () =
  let buf = Bytes.create 1 in
  while (Unix.read Unix.stdin buf 0 1) > 0 && 
        not (let c = Bytes.get buf 0 in c >= 'A' && c <= 'Z' || c >= 'a' && c <= 'z') do
    ()
  done

(** Read and process input *)
let read_input () =
  let c = read_char () in
  match c with
  | '\x1B' -> (* ESC character *)
      (* Skip the rest of escape sequence *)
      skip_escape_sequence ();
      ' '  (* Return a space which will be ignored *)
  | c -> Char.lowercase_ascii c

(** Game loop *)
let rec game_loop game =
  Ui.display_game game;
  flush stdout;
  
  if game.Game.game_over then (
    let input = read_input () in
    if input = 'q' then
      Printf.printf "\nThanks for playing!\n"
    else (
      let new_game = Game.init_game () in
      game_loop new_game
    )
  ) else (
    let input = read_input () in
    if input = 'q' then (
      Printf.printf "\nThanks for playing!\n";
      flush stdout
    ) else if input = 'r' then (
      let new_game = Game.init_game () in
      game_loop new_game
    ) else (
      match input with
      | 'w' -> (* Move Up *)
        let new_game = Game.make_move game Game.Up in
        game_loop new_game
      | 's' -> (* Move Down *)
        let new_game = Game.make_move game Game.Down in
        game_loop new_game
      | 'a' -> (* Move Left *)
        let new_game = Game.make_move game Game.Left in
        game_loop new_game
      | 'd' -> (* Move Right *)
        let new_game = Game.make_move game Game.Right in
        game_loop new_game
      | _ -> 
        game_loop game
    )
  )

(** Main entry point *)
let () =
  let original_term = setup_raw_mode () in
  
  Printf.printf "\x1B[2J\x1B[H";  (* Clear screen and move cursor to top *)
  Printf.printf "Welcome to 2048!\n";
  Printf.printf "Combine tiles to reach 2048!\n";
  Printf.printf "Press any key to start...";
  flush stdout;
  
  let _ = read_input () in
  let initial_game = Game.init_game () in
  
  (try
    game_loop initial_game
  with e -> 
    restore_terminal_mode original_term;
    raise e);
  
  restore_terminal_mode original_term