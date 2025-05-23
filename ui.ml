(** Display utilities for the 2048 game *)

(** ANSI color codes *)
let reset = "\027[0m"
let bold = "\027[1m"
let green = "\027[32m"
let yellow = "\027[33m"
let blue = "\027[34m"
let magenta = "\027[35m"
let cyan = "\027[36m"
let red = "\027[31m"

(** Get color for a tile value *)
let get_tile_color = function
  | 0 -> ""
  | 2 -> green
  | 4 -> yellow
  | 8 -> blue
  | 16 -> magenta
  | 32 -> cyan
  | 64 -> red
  | _ -> bold

(** Clear screen *)
let clear_screen () = 
  print_string "\027[2J\027[H";
  flush_all ()

(** Display the game board *)
let display_board board =
  Printf.printf "\n┌──────┬──────┬──────┬──────┐\n";
  for i = 0 to 3 do
    Printf.printf "│";
    for j = 0 to 3 do
      let value = board.(i).(j) in
      let color = get_tile_color value in
      if value = 0 then
        Printf.printf "      │"
      else
        Printf.printf "%s%4d%s  │" color value reset
    done;
    Printf.printf "\n";
    if i < 3 then
      Printf.printf "├──────┼──────┼──────┼──────┤\n"
  done;
  Printf.printf "└──────┴──────┴──────┴──────┘\n"

(** Display game status *)
let display_status game =
  Printf.printf "\n%s=== 2048 GAME ===%s\n" bold reset;
  Printf.printf "Score: %s%d%s\n" yellow game.Game.score reset;
  if Game.has_won game.board then
    Printf.printf "%sYou Won! Congratulations!%s\n" green reset;
  if game.game_over then
    Printf.printf "%sGame Over!%s\n" red reset

(** Display controls *)
let display_controls () =
  Printf.printf "\nControls:\n";
  Printf.printf "  w - Move Up\n";
  Printf.printf "  s - Move Down\n";
  Printf.printf "  a - Move Left\n";
  Printf.printf "  d - Move Right\n";
  Printf.printf "  r - Restart\n";
  Printf.printf "  q - Quit\n";
  Printf.printf "\nEnter your move: "

(** Display the complete game state *)
let display_game game =
  clear_screen ();
  display_status game;
  display_board game.board;
  if not game.game_over then
    display_controls ()
  else
    Printf.printf "\nPress any key to restart or q to quit..."