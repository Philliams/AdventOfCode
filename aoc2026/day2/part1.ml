let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day2") filename in
    In_channel.with_open_text file_path In_channel.input_all;;

let s : string = read_file "input.txt";;

let stops = List.init (String.length s) (String.get s);;

let lookup_tbl =
  [ ('r', 0); ('o', 1); ('y', 2); ('g', 3); ('b', 4); ('v', 5) ]
  |> List.to_seq
  |> Hashtbl.of_seq;;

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
    stops;;

print_int distance;;
print_newline ();;
