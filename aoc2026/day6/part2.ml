module IntSet = Set.Make(Int)

let cartesian_product xs ys =
  List.concat_map (fun x -> List.map (fun y -> (x, y)) ys) xs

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

(* let start_id = 7;; *)
let start_id = 2026;;

let anchors =
  [ (1, (47,30)); (2, (29,59)); (3, (56,35))]
  |> List.to_seq
  |> Hashtbl.of_seq

(* let anchors =
  [ (1, (11,20)); (2, (10,22)); (3, (12,20))]
  |> List.to_seq
  |> Hashtbl.of_seq *)

let bfs_find_distances edges start =
  let visited = ref IntSet.empty in
  let queue = Queue.create () in
  let result = ref [] in

  visited := IntSet.add start !visited;
  Queue.add (start, 0) queue;

  while not (Queue.is_empty queue) && List.length !result < 3 do
    let node, dist = Queue.pop queue in

    if node > 0 && node <= 3 then result := (node, dist) :: !result;

    let neighbors =
      match Hashtbl.find_opt edges node with
      | Some ns -> ns
      | None -> IntSet.empty
    in
    IntSet.iter
      (fun neighbor ->
        if not (IntSet.mem neighbor !visited) then (
          visited := IntSet.add neighbor !visited;
          Queue.add (neighbor, dist + 1) queue)
        )
      neighbors
  done;

  !result;;

let edge_distances = bfs_find_distances all_edges start_id;;

let () =
    List.iter
        (fun (node, dist) ->
            Printf.printf "Node: %d, Distance: %d\n" node dist
        )
        edge_distances;;

(* 
    this sets up the system of equations:

    |x-47|+|y-30| = d1 (32)
    |x-29|+|y-59| = d2 (15)
    |x-56|+|y-35| = d3 (36)

    A simple test would be to walk the edge of one of the squares until all the distances match, but this would be O(d)
    where d is the distance to the chosen anchor.

    A better way is to transform the problem by rotating 45 degrees,. The problem becomes axis-aligned rectangles

    To find the intersection of axis aligned rectangles, we take the max of the bottom left edges, and the min of the top right edges

*)

let solution_data = List.map (
    fun (id, dist) ->
        let (x, y) = (Hashtbl.find anchors id) in
        (id, dist, (x + y, x - y) )) edge_distances;;

let (_, dist, (u, v)) = List.nth solution_data 0;;

let (x_min, y_min) = List.fold_left 
    (
        fun (a, b) (id, dist, (x_, y_)) -> (max a (x_ - dist), max b (y_ - dist))
    )
    (u - dist, v - dist)
    solution_data;;

let (x_max, y_max) = List.fold_left
    (
        fun (a, b) (id, dist, (x_, y_)) -> (min a (x_ + dist), min b (y_ + dist))
    )
    (u + dist, v + dist)
    solution_data;;

let all_xs = List.init (x_max - x_min + 1) (fun i -> x_min + i);;
let all_ys = List.init (y_max - y_min + 1) (fun i -> y_min + i);;
let all_solutions = cartesian_product all_xs all_ys;;

let validate_sol (x, y) = List.fold_left
        (
            fun acc (_, dist, (a, b)) -> max (abs (x - a)) (abs (y - b)) = dist && acc
        )
        true
        solution_data;;

let solution = List.filter validate_sol all_solutions;;

let () =
  List.iter (fun (a, b) -> Printf.printf "sol (%d, %d)\n" a b) solution;;

let () =
  List.iter (fun (a, b) -> Printf.printf "sol (%d, %d)\n" ((a + b) / 2) ((a - b) / 2)) solution;;


let () =
    List.iter
        (fun (id, dist, (x, y)) ->
            Printf.printf "(%d, %d, (%d, %d))\n" id dist x y
        )
        solution_data;;

let () =
    Printf.printf "Bottom left: (%d, %d)\n" x_min y_min;

    Printf.printf "Top right: (%d, %d)\n" x_max y_max;;
