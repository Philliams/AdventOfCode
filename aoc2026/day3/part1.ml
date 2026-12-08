module IntSet = Set.Make(Int);;

let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day3") filename in
    In_channel.with_open_text file_path In_channel.input_lines;;

let lines : string list = read_file "input.txt";;

let get_tree_coords_in_line line = 
    (* convert line to list of # and . *)
    let chars = List.init (String.length line) (String.get line) in
    let positions = List.mapi (fun i x -> (i, x)) chars in
    let trees = List.filter (fun (i, x) -> x == '#') positions in
    let tree_positions = List.map (fun (i, x) -> i) trees in
    IntSet.of_list tree_positions;;

let trees_by_line = List.map (fun l -> get_tree_coords_in_line l) lines;;

let check_tree_exists (x, y) size = 

    let flag1 = match List.nth_opt trees_by_line y with
        | None -> false
        | Some set -> IntSet.mem (x + size) set in

    let flag2 = match List.nth_opt trees_by_line (y + size) with
        | None -> false
        | Some set -> IntSet.mem x set in

    let flag3 = match List.nth_opt trees_by_line (y + size) with
        | None -> false
        | Some set -> IntSet.mem (x + size) set in

    (flag1 && flag2 && flag3);;

let print_list_of_sets (sets : IntSet.t list) =
  List.iter (fun s ->
    print_string "{ ";
    IntSet.iter (fun x -> Printf.printf "%d " x) s;
    print_endline "}"
  ) sets;;



let rec count_all_squares y lst =
    match lst with
        | [] -> 0
        | x :: xs -> List.fold_left
        ( + )
        0
        (
        List.map
            (fun z -> Bool.to_int (check_tree_exists (x, y) (z - x)))
            xs
        )
        + count_all_squares y xs;;


let count = List.fold_left
    ( + )
    0
    (List.mapi (fun i set -> count_all_squares i (IntSet.to_list set)) trees_by_line);;

(* List.mapi
    (fun i x -> Printf.printf "%d: %s\n" i x)
    lines;;
print_list_of_sets trees_by_line;; *)
Printf.printf "%d\n" count;;