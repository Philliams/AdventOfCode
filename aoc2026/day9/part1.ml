module IntSet = Set.Make(Int)

type node = {
    degree : int;
    l : node option;
    r : node option;
    u : node option;
    d : node option;
    x : int;
    y : int;
    n_type : char;
};;

let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day9") filename in
    In_channel.with_open_text file_path In_channel.input_lines;;

let lines : string list = read_file "test_input_2.txt";;

let grid : (int * int, char) Hashtbl.t = Hashtbl.create 64;;
let graph : (int * int, node) Hashtbl.t = Hashtbl.create 64;;

List.iteri
    (fun i line ->
        let chars = List.init (String.length line) (String.get line) in
        List.iteri
            (fun j c -> 
                if c <> '#' then Hashtbl.replace grid (i, j + 1) c 
            )
        chars
    )
    lines;;


(*  *)

Hashtbl.iter
    ( fun (i, j) c ->

        let l = Hashtbl.find_opt grid (i - 1, j) in
        let r = Hashtbl.find_opt grid (i + 1, j) in
        let u = Hashtbl.find_opt grid (i, j - 1) in
        let d = Hashtbl.find_opt grid (i, j + 1) in

        let degree = List.length (List.filter Option.is_some [l; r; u; d]) in

        let is_l = Option.is_some l in
        let is_r = Option.is_some r in
        let is_u = Option.is_some u in
        let is_d = Option.is_some d in

        let node_type = (
            if is_l && is_r then '-'
            else if is_l && is_u then 'J'
            else if is_l && is_d then '7'
            else if is_r && is_u then 'L'
            else if is_r && is_d then 'F'
            else if is_d && is_u then '|'
            else '!'
        ) in
        

        Hashtbl.replace graph (i, j) {
            degree = degree;
            n_type = node_type;
            x = i;
            y = j;
            l = None;
            r = None;
            u = None;
            d = None;
        };
    )
    grid;;

let print_time_lookup c = 
    if c = '|' then 2
    else if c = '-' then 3
    else if c = 'F' then 5
    else if c = '7' then 7
    else if c = 'L' then 11
    else if c = 'J' then 13
    else -1

let print_time = Hashtbl.fold
    (
        fun (i, j) node acc -> 
            let increment = (print_time_lookup node.n_type) * (1 * node.y + 1_000 * node.x) in
            acc + increment

    )
    graph
    0;;

List.iter print_endline lines;;

Hashtbl.iter
    (fun (i, j) c ->
        Printf.printf "(%d, %d): %c\n" i j c
    )
    grid;;

Printf.printf "%d\n" print_time;;