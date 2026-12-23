module EdgeSet = Set.Make(struct
    type t = int * int * int * int
    let compare = Stdlib.compare
end);;

let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day9") filename in
    In_channel.with_open_text file_path In_channel.input_lines;;

let lines : string list = read_file "input.txt";;

let grid : (int * int, char) Hashtbl.t = Hashtbl.create 64;;

List.iteri
    (fun i line ->
        let chars = List.init (String.length line) (String.get line) in
        List.iteri
            (fun j c -> 
                if c <> '#' then Hashtbl.replace grid (j, i) c 
            )
        chars
    )
    lines;;


(*  *)

let edge_lookup c (i, j) = 

    let u = (i, j - 1) in
    let d = (i, j + 1) in
    let l = (i - 1, j) in
    let r = (i + 1, j) in

    if c = '-' then [l;r]
    else if c = 'J' then [l;u]
    else if c = 'L' then [r;u]
    else if c = '7' then [l;d]
    else if c = 'F' then [r;d]
    else if c = '|' then [u;d]
    else if c = '.' then [l;r;u;d]
    else []

let print_time_lookup c = 
    if c = '|' then 2
    else if c = '-' then 3
    else if c = 'F' then 5
    else if c = '7' then 7
    else if c = 'L' then 11
    else if c = 'J' then 13
    else -1

let edges = Hashtbl.fold
    (fun (i, j) c acc ->
        
        let edges = List.filter
            (fun (x, y) ->
                match Hashtbl.find_opt grid (x, y) with
                | Some n_type ->
                    List.mem (i, j) (edge_lookup n_type (x, y))
                | None -> false
            )
            (edge_lookup c (i, j))
        in

        let new_acc = List.fold_left
            (fun acc (x, y) ->
                let s1 = EdgeSet.add (i, j, x, y) acc in
                let s2 = EdgeSet.add (x, y, i, j) s1 in
                s2
            )
            acc
            edges
        in

        new_acc

    )
    grid
    EdgeSet.empty;;

(* the printing works properly   *)

let print_time_lookup c = 
    if c = '|' then 2
    else if c = '-' then 3
    else if c = 'F' then 5
    else if c = '7' then 7
    else if c = 'L' then 11
    else if c = 'J' then 13
    else 0

let degree edges (i, j) =
    List.fold_left
        (fun acc (x, y) ->
            if EdgeSet.mem (i, j, x, y) edges then acc + 1
            else acc
        )
        0
        [(i - 1, j); (i + 1, j); (i, j - 1); (i, j + 1)]

let iteratively_infer grid edges = 
    let keys = Hashtbl.to_seq_keys grid |> List.of_seq in
    let deg_2_nodes = List.filter
        (fun (i, j) -> 2 = degree edges (i, j)
        )
        keys
    in

    (* this maps all the constrained cases where there are no degrees of freedom *)
    List.iter
        (fun (i, j) ->
            let l = EdgeSet.mem (i, j, i - 1, j) edges in
            let r = EdgeSet.mem (i, j, i + 1, j) edges in
            let u = EdgeSet.mem (i, j, i, j - 1) edges in
            let d = EdgeSet.mem (i, j, i, j + 1) edges in

            if Hashtbl.find grid (i, j) = '.' then
                let node_type =
                    if l && r then '-'
                    else if l && u then 'J'
                    else if l && d then '7'
                    else if r && u then 'L'
                    else if r && d then 'F'
                    else if u && d then '|'
                    else '.'
                in

                Hashtbl.replace grid (i, j) node_type
            else
                ()
        )
        deg_2_nodes;

    (* 
        now, look at all the nodes with degree > 2,
        but where there are two neighbouring nodes that are fixed.
        This forces the selection of a specific char
    *)
    let unconstrained_nodes = List.filter
        (fun (i, j) -> Hashtbl.find grid (i, j) = '.' && 2 < degree edges (i, j)
        )
        keys
    in

    List.fold_left
        (fun acc (i, j) ->

            let is_constrained (x, y) =
                match Hashtbl.find_opt grid (x, y) with
                | Some c when c <> '.' ->
                    EdgeSet.mem (i, j, x, y) acc &&
                    List.mem (i, j) (edge_lookup c (x, y))
                | _ -> false
            in


            let l = is_constrained (i - 1, j) in
            let r = is_constrained (i + 1, j) in
            let u = is_constrained (i, j - 1) in
            let d = is_constrained (i, j + 1) in

            let node_type =
                match (l, r, u, d) with
                | (true, true, false, false) -> '-'
                | (true, false, true, false) -> 'J'
                | (true, false, false, true) -> '7'
                | (false, true, true, false) -> 'L'
                | (false, true, false, true) -> 'F'
                | (false, false, true, true) -> '|'
                | _ -> '.'
            in

            if node_type = '.' then
                acc
            else (
                Hashtbl.replace grid (i, j) node_type;

                let remaining_edges = EdgeSet.filter
                    (fun (x1, y1, x2, y2) ->
                        (x1, y1) <> (i, j) &&
                        (x2, y2) <> (i, j)
                    )
                    acc
                in 

                let edges = List.filter
                    (fun e -> Option.is_some (Hashtbl.find_opt grid e))
                    (edge_lookup node_type (i, j))
                in

                let new_acc = List.fold_left
                    (fun acc (x, y) ->
                        let s1 = EdgeSet.add (i, j, x, y) acc in
                        let s2 = EdgeSet.add (x, y, i, j) s1 in
                        s2
                    )
                    remaining_edges
                    edges
                in

                new_acc
            )
        )
        edges
        unconstrained_nodes;;

    
(* Do the inference *)

let current_edges = ref edges;;
let changed = ref true;;

print_endline " ==== START ====";

(* List.iteri
    (fun i line ->
        String.iteri
            (fun j _ ->
                let c = Option.value
                    (Hashtbl.find_opt grid (j, i))
                    ~default:'#'
                in
                print_char c
            )
            line;
        print_newline ()
    )
    lines;;

print_endline "===================="; *)

while !changed do
    let previous_grid = Hashtbl.copy grid in
    let new_edges = iteratively_infer grid !current_edges in

    let edges_changed =
        not (EdgeSet.equal !current_edges new_edges)
    in

    let grid_changed = Hashtbl.fold
        (fun coords c acc ->
            acc || Hashtbl.find_opt previous_grid coords <> Some c
        )
        grid
        false
    in

    changed := edges_changed || grid_changed;
    current_edges := new_edges;


done;;

let edges = !current_edges;;


(* List.iter print_endline lines;; *)

(* Hashtbl.iter
    (fun (i, j) c ->
        Printf.printf "(%d, %d): %c\n" i j c
    )
    grid;; *)

print_endline "====================";;

(* List.iteri
    (fun i line ->
        String.iteri
            (fun j _ ->
                let c = Option.value
                    (Hashtbl.find_opt grid (j, i))
                    ~default:'#'
                in
                print_char c
            )
            line;
        print_newline ()
    )
    lines;; *)


let total_print_time = Hashtbl.fold
    (
        fun (i, j) node acc -> 
            let increment = (print_time_lookup node) * ((j + 1) + 1_000 * i) in
            acc + increment

    )
    grid
    0;;

Printf.printf "%d\n" total_print_time;;

(* EdgeSet.iter
    (fun (x1, y1, x2, y2) ->
        Printf.printf "(%d, %d) -> (%d, %d)\n" x1 y1 x2 y2
    )
    edges;; *)