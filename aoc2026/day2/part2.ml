let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day2") filename in
    In_channel.with_open_text file_path In_channel.input_all;;

let s : string = read_file "input.txt";;
(* let s = "vrvbvg";; *)
(* let s = "groovyyoyo";; *)
(* let s = "roygbvroygbvroygbv" *)

let stops = List.init (String.length s) (String.get s);;


let lookup_tbl =
  [ ('r', 0); ('o', 1); ('y', 2); ('g', 3); ('b', 4); ('v', 5) ]
  |> List.to_seq
  |> Hashtbl.of_seq;;

(* we want to start on R to maximize the starting distance *)
(* then, we want to traverse in reverse order, with the stops sorted *)
(* same stop multiple times in a row maximizes distance (d=6), then we need to find transitions to maximize distances *)
(* when stop type changes r->v: d=5, v->b: d=5, etc. *)
let lookup_tbl_ordering =
  [ ('r', 5); ('o', 0); ('y', 1); ('g', 2); ('b', 3); ('v', 4) ]
  |> List.to_seq
  |> Hashtbl.of_seq;;

(* we sort stops in reverse order, R -> V -> B -> G -> Y -> O *)
let sorted = List.sort (fun a b -> compare (Hashtbl.find lookup_tbl_ordering b) (Hashtbl.find lookup_tbl_ordering a)) stops;;

let start_state = ('r', 0);;

let (_, distance) = List.fold_left 
    (
        fun (curr_pos, total) new_pos -> 
            let a = Hashtbl.find lookup_tbl curr_pos in
            let b = Hashtbl.find lookup_tbl new_pos in
            let delta = match a, b with
            | a, b when a = b -> 6 (* go to next of same stop, distance = 6 *)
            | a, b when a > b -> 6 - a + b (* go to stop in next block, distance = 6 - a + b *)
            | _, _ -> b - a (* go to stop in same block, distance = b - a *)
            in
        (new_pos, total + delta)
    )
    start_state
    sorted;;


print_int distance;;
print_newline ();;
