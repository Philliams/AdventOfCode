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

(* Do the recursive back-tracking solve *)

let recurse_solve_unresolved grid edges =

    (* 
        DISCLAIMER:

        Part 2 is asking to resolve the remaining `.`
        nodes such that the resulting circuit forms a euleur tour.

        There are many standard algorithms to implement this, but
        it's almost christmas and that's somewhat overkill.

        Instead, we're going to guess a character for an unresolved node
        then iteratively refine to kind of brute-force the problem

        The code below is AI-generated

        Solves in ~20900 iterations
    *)

    (* Return all remaining possible neighbours *)
    let neighbours edges (i, j) =
        List.filter
            (fun (x, y) -> EdgeSet.mem (i, j, x, y) edges)
            (edge_lookup '.' (i, j))
    in

    (* Count unresolved cells *)
    let count_unresolved grid =
        Hashtbl.fold
            (fun _ c acc -> if c = '.' then acc + 1 else acc)
            grid
            0
    in

    (* Apply existing inference algorithm until convergence *)
    let rec propagate grid edges =
        let previous_count = count_unresolved grid in
        let new_edges = iteratively_infer grid edges in

        if EdgeSet.equal edges new_edges &&
            previous_count = count_unresolved grid then
            new_edges
        else
            propagate grid new_edges
    in

    (* Determine whether the candidate graph is connected *)
    let is_connected grid edges =
        let visited = Hashtbl.create (Hashtbl.length grid) in

        let rec visit = function
            | [] -> ()
            | pos :: rest ->
                if Hashtbl.mem visited pos then
                    visit rest
                else (
                    Hashtbl.replace visited pos ();
                    visit (List.rev_append (neighbours edges pos) rest)
                )
        in

        match Hashtbl.to_seq_keys grid |> List.of_seq with
        | [] -> false
        | start :: _ ->
            visit [start];
            Hashtbl.length visited = Hashtbl.length grid
    in

    (* Check whether all nodes satisfy their degree constraints *)
    (* A euleur tour will have all edges with degree = 2 *)
    let valid_degrees grid edges =
        Hashtbl.fold
            (fun (i, j) c acc ->
                acc &&
                if c = '.' then
                    degree edges (i, j) >= 2
                else
                    degree edges (i, j) = 2 &&
                    List.for_all
                        (fun (x, y) -> EdgeSet.mem (i, j, x, y) edges)
                        (edge_lookup c (i, j))
            )
            grid
            true
    in

    (* Determine valid characters for an unresolved node *)
    let possible_types grid edges pos =
        let possible = neighbours edges pos in

        let mandatory = List.filter
            (fun coords ->
                Hashtbl.find grid coords <> '.'
            )
            possible
        in

        List.filter
            (fun c ->
                let required = edge_lookup c pos in

                List.for_all
                    (fun coords -> List.mem coords possible)
                    required
                &&
                List.for_all
                    (fun coords -> List.mem coords required)
                    mandatory
            )
            ['-'; '|'; 'J'; 'L'; '7'; 'F']
    in

    (* Select unresolved node with fewest valid characters *)
    let select_node grid edges =
        Hashtbl.fold
            (fun pos c acc ->
                if c <> '.' then
                    acc
                else
                    let options = possible_types grid edges pos in

                    match acc with
                    | None -> Some (pos, options)
                    | Some (_, best_options) ->
                        if List.length options < List.length best_options then
                            Some (pos, options)
                        else
                            acc
            )
            grid
            None
    in

    (* Assign character and eliminate incompatible edges *)
    let assign_type grid edges (i, j) c =
        Hashtbl.replace grid (i, j) c;

        let allowed = edge_lookup c (i, j) in

        List.fold_left
            (fun acc (x, y) ->
                if List.mem (x, y) allowed then
                    acc
                else
                    acc
                    |> EdgeSet.remove (i, j, x, y)
                    |> EdgeSet.remove (x, y, i, j)
            )
            edges
            (neighbours edges (i, j))
    in

    (* Recursive backtracking algorithm *)
    (* Thread-safe shared state *)
let iterations = Atomic.make 0 in
let solution = Atomic.make None in

(* Reserve one domain for the main execution *)
let max_domains = Domain.recommended_domain_count () in
let available_domains = Atomic.make (max 0 (max_domains - 1)) in

Printf.printf "Using up to %d domains\n%!" max_domains;

(* Check whether another domain has found a solution *)
let finished () =
    Option.is_some (Atomic.get solution)
in

(* Atomically reserve an available domain *)
let rec acquire_domain () =
    let available = Atomic.get available_domains in

    if available <= 0 then
        false
    else if Atomic.compare_and_set
        available_domains available (available - 1) then
        true
    else
        acquire_domain ()
in

(* Recursive parallel backtracking *)
let rec solve grid edges =

    if finished () then
        ()
    else (
        let edges = propagate grid edges in

        (* adding parallelism because it's slow *)
        let iteration = Atomic.fetch_and_add iterations 1 + 1 in

        if iteration mod 100 = 0 then
            Printf.printf
                "Iterations: %d | Unresolved cells: %d\n%!"
                iteration (count_unresolved grid);

        if finished () then
            ()
        else if not (valid_degrees grid edges) ||
                not (is_connected grid edges) then
            ()
        else
            match select_node grid edges with

            (* Publish the first successful solution *)
            | None ->
                ignore (
                    Atomic.compare_and_set
                        solution
                        None
                        (Some (grid, edges))
                )

            | Some (_, []) ->
                ()

            | Some (pos, options) ->

                let rec solve_options = function
                    | [] -> ()

                    | c :: rest ->
                        if finished () then
                            ()
                        else (
                            let new_grid = Hashtbl.copy grid in
                            let new_edges =
                                assign_type new_grid edges pos c
                            in

                            if rest <> [] && acquire_domain () then (

                                (* Explore this branch in parallel *)
                                let worker = Domain.spawn
                                    (fun () ->
                                        Fun.protect
                                            ~finally:(fun () ->
                                                Atomic.incr available_domains
                                            )
                                            (fun () ->
                                                solve new_grid new_edges
                                            )
                                    )
                                in

                                (* Explore other branches locally *)
                                Fun.protect
                                    ~finally:(fun () ->
                                        Domain.join worker
                                    )
                                    (fun () ->
                                        solve_options rest
                                   )

                            ) else (

                                (* No available domain: solve sequentially *)
                                solve new_grid new_edges;
                                solve_options rest

                            )
                        )
                in

                solve_options options
        )
    in

    solve (Hashtbl.copy grid) edges;

    Atomic.get solution;;

let grid, edges =
    match recurse_solve_unresolved grid edges with
    | Some result ->
        print_endline "Circuit solved!";
        result
    | None ->
        failwith "No valid circuit exists";;

(* List.iter print_endline lines;; *)

(* Hashtbl.iter
    (fun (i, j) c ->
        Printf.printf "(%d, %d): %c\n" i j c
    )
    grid;; *)

print_endline "====================";;

List.iteri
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

let remaining = Hashtbl.fold
    (fun _ c acc ->
        if c = '.' then acc + 1
        else acc
    )
    grid
    0;;

Printf.printf "Unresolved cells: %d\n" remaining;;