module IntSet = Set.Make(Int)

let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day6") filename in
    In_channel.with_open_text file_path In_channel.input_lines;;

let lines : string list = read_file "input.txt";;

let edge_list = List.map
    (
        fun s ->
            let sections = String.split_on_char '-' s in
            let edge_ids = String.split_on_char ',' (List.nth sections 1) in
            (int_of_string (List.nth sections 0), IntSet.of_list (List.map int_of_string edge_ids))
    )
    lines;;

(* build a hash tbl of node -> edges, and identify a corner node *)
let edge_table : (int, IntSet.t) Hashtbl.t = Hashtbl.create 1000;;
let node_set = IntSet.empty;;


let all_edges, all_nodes = List.fold_left
    (
        fun (edge_acc, node_acc) (node, edges) ->
            (* running hash set of all nodes *)
            let all_nodes = IntSet.union (IntSet.add node node_acc) edges in

            (* add edges to current node *)
            let curr_edges = Hashtbl.find_opt edge_acc node |> Option.value ~default:IntSet.empty in
            Hashtbl.replace edge_acc node (IntSet.union edges curr_edges);

            (* add inverse edges *)
            IntSet.iter (
                fun n -> 
                let inv_edges = Hashtbl.find_opt edge_acc n |> Option.value ~default:IntSet.empty in
                Hashtbl.replace edge_acc n (IntSet.add node inv_edges)
            )
            edges;
            (edge_acc, all_nodes)
    )
    (edge_table, node_set)
    edge_list;;

let m = int_of_float (sqrt (float_of_int (IntSet.cardinal all_nodes)));;
let taxicab_distance = (m / 2) + 1;;

let first_corner = all_nodes |> IntSet.to_seq |> Seq.find 
    (fun e -> IntSet.cardinal (Hashtbl.find all_edges e) = 2) |> Option.get;;

let rec walk_diagonal node visited edge_table depth target_depth =
    if target_depth = depth then
        node
    else
        let edges = IntSet.diff (Hashtbl.find edge_table node) visited in
        let u = IntSet.min_elt edges in
        let v = IntSet.max_elt edges in

        let new_corner =
            IntSet.inter
                (Hashtbl.find edge_table u)
                (Hashtbl.find edge_table v)
            |> IntSet.remove node
            |> IntSet.min_elt
        in

        walk_diagonal new_corner (IntSet.union visited (IntSet.of_list [node; u; v])) edge_table (depth+1) target_depth

let middle_node = walk_diagonal first_corner IntSet.empty all_edges 1 taxicab_distance

(* let () =
    Printf.printf "All edges:\n";
    Hashtbl.iter
        (fun node edges ->
            Printf.printf "%d -> [" node;
            IntSet.iter (Printf.printf "%d ") edges;
            Printf.printf "]\n"
        )
        all_edges;;


let () =
    Printf.printf "All nodes: ";
    IntSet.iter (Printf.printf "%d ") all_nodes;
    print_newline ();; *)

(* let () = Printf.printf "First corner: %d\n" first_corner;;
let () = Printf.printf "Square side length: %d\n" m;;
let () = Printf.printf "Taxicab length: %d\n" taxicab_distance;; *)
let () = Printf.printf "Middle Node ID: %d\n" middle_node;;