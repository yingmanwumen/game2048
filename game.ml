(** Game state and board representation *)
type board = int array array

type direction = Up | Down | Left | Right

type game_state = {
  board : board;
  score : int;
  game_over : bool;
}

(** Create a new empty board *)
let create_board () = Array.make_matrix 4 4 0

(** Add a random tile (2 or 4) to an empty position *)
let add_random_tile board =
  let empty_positions = ref [] in
  for i = 0 to 3 do
    for j = 0 to 3 do
      if board.(i).(j) = 0 then
        empty_positions := (i, j) :: !empty_positions
    done
  done;
  match !empty_positions with
  | [] -> board
  | positions ->
    let (i, j) = List.nth positions (Random.int (List.length positions)) in
    let value = if Random.int 10 < 9 then 2 else 4 in
    board.(i).(j) <- value;
    board

(** Initialize a new game *)
let init_game () =
  Random.self_init ();
  let board = create_board () in
  let board = add_random_tile board in
  let board = add_random_tile board in
  { board; score = 0; game_over = false }

(** Move and merge tiles in one direction *)
let move_line line =
  let non_zero = Array.to_list line |> List.filter ((<>) 0) in
  let rec merge acc score = function
    | [] -> (List.rev acc, score)
    | [x] -> (List.rev (x :: acc), score)
    | x :: y :: rest when x = y ->
      merge ((x * 2) :: acc) (score + x * 2) rest
    | x :: rest ->
      merge (x :: acc) score rest
  in
  let (merged, score) = merge [] 0 non_zero in
  let result = Array.make 4 0 in
  List.iteri (fun i v -> result.(i) <- v) merged;
  (result, score)

(** Rotate board 90 degrees clockwise *)
let rotate_clockwise board =
  let new_board = Array.make_matrix 4 4 0 in
  for i = 0 to 3 do
    for j = 0 to 3 do
      new_board.(j).(3 - i) <- board.(i).(j)
    done
  done;
  new_board

(** Rotate board 90 degrees counterclockwise *)
let rotate_counterclockwise board =
  let new_board = Array.make_matrix 4 4 0 in
  for i = 0 to 3 do
    for j = 0 to 3 do
      new_board.(3 - j).(i) <- board.(i).(j)
    done
  done;
  new_board

(** Apply move in given direction *)
let move_board board direction =
  (* First rotate the board so the desired direction becomes left *)
  let rotated_board = ref (Array.map Array.copy board) in
  (match direction with
  | Left -> ()  (* No rotation needed *)
  | Right -> 
      rotated_board := rotate_clockwise !rotated_board;
      rotated_board := rotate_clockwise !rotated_board
  | Up -> 
      rotated_board := rotate_counterclockwise !rotated_board
  | Down -> 
      rotated_board := rotate_clockwise !rotated_board);
  
  let total_score = ref 0 in
  let moved = ref false in
  
  (* Move all rows to the left *)
  for i = 0 to 3 do
    let old_line = Array.copy !rotated_board.(i) in
    let (new_line, line_score) = move_line !rotated_board.(i) in
    !rotated_board.(i) <- new_line;
    total_score := !total_score + line_score;
    if old_line <> new_line then moved := true
  done;
  
  (* Rotate back *)
  (match direction with
  | Left -> ()  (* No rotation needed *)
  | Right -> 
      rotated_board := rotate_counterclockwise !rotated_board;
      rotated_board := rotate_counterclockwise !rotated_board
  | Up -> 
      rotated_board := rotate_clockwise !rotated_board
  | Down -> 
      rotated_board := rotate_counterclockwise !rotated_board);
  
  (!rotated_board, !total_score, !moved)

(** Check if game is over *)
let is_game_over board =
  (* Check for empty cells *)
  let has_empty = ref false in
  for i = 0 to 3 do
    for j = 0 to 3 do
      if board.(i).(j) = 0 then has_empty := true
    done
  done;
  
  if !has_empty then false
  else
    (* Check for possible merges *)
    let can_merge = ref false in
    for i = 0 to 3 do
      for j = 0 to 2 do
        if board.(i).(j) = board.(i).(j + 1) then can_merge := true
      done
    done;
    for i = 0 to 2 do
      for j = 0 to 3 do
        if board.(i).(j) = board.(i + 1).(j) then can_merge := true
      done
    done;
    not !can_merge

(** Check if player has won (reached 2048) *)
let has_won board =
  let won = ref false in
  for i = 0 to 3 do
    for j = 0 to 3 do
      if board.(i).(j) >= 2048 then won := true
    done
  done;
  !won

(** Make a move *)
let make_move game direction =
  if game.game_over then game
  else
    let (new_board, points, moved) = move_board game.board direction in
    if moved then
      let board_with_tile = add_random_tile new_board in
      let new_score = game.score + points in
      let game_over = is_game_over board_with_tile in
      { board = board_with_tile; score = new_score; game_over }
    else
      game