module IntPairSet = Set.Make(struct
    type t = int * int
    let compare = Stdlib.compare
end);;

let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day3") filename in
    In_channel.with_open_text file_path In_channel.input_lines;;

let lines : string list = read_file "input.txt";;

let get_tree_coords_in_line line y = 
    (* convert line to list of # and . *)
    let chars = List.init (String.length line) (String.get line) in
    let positions = List.mapi (fun i x -> (i, x)) chars in
    let trees = List.filter (fun (i, x) -> x == '#') positions in
    (* double the grid size so that finding the midpoint can be done with integers *)
    let tree_positions = List.map (fun (i, x) -> (2 * i, 2 * y)) trees in
    IntPairSet.of_list tree_positions;;

let check_tree_exists (x, y) (p, q) coords = 

    let mx = (x + p) / 2 in
    let my = (y + q) / 2 in

    let dx = p - mx in
    let dy = q - my in

    let u = (mx - dy, my + dx) in
    let v = (mx + dy, my - dx) in

    let flag1 = IntPairSet.mem u coords in
    let flag2 = IntPairSet.mem v coords in

    (flag1 && flag2)
    

let (_, all_coords) = List.fold_left
    (
        fun (i, acc_set) x -> (
            i + 1,    
            IntPairSet.union acc_set (
                get_tree_coords_in_line x i
            )
        )
    )
    (0, IntPairSet.empty)
    lines;;

let rec count_all_squares lst =
    match lst with
        | [] -> 0
        | (x, y) :: xs -> List.fold_left
        ( + )
        0
        (
        List.map
            (fun (p, q) -> Bool.to_int (check_tree_exists (x, y) (p , q) all_coords))
            xs
        )
        + count_all_squares xs;;

let count = count_all_squares (IntPairSet.to_list all_coords);;

(* List.mapi
    (fun i x -> Printf.printf "%d: %s\n" i x)
    lines;;

print_string "{ ";;
IntPairSet.iter (fun (x, y) -> Printf.printf "(%d, %d) " x y) all_coords;;
print_endline "}";; *)

(* divide by 2 because it double counts *)
Printf.printf "%d\n" (count / 2);;