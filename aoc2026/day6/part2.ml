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

(* let's get only the corners and edges *)

let m = int_of_float (sqrt (float_of_int (IntSet.cardinal all_nodes)));;

let first_corner = all_nodes |> IntSet.to_seq |> Seq.find 
    (fun e -> IntSet.cardinal (Hashtbl.find all_edges e) = 2) |> Option.get;;

let bfs_find_corners edges start =
  let visited = ref IntSet.empty in
  let queue = Queue.create () in
  let result = ref [] in

  visited := IntSet.add start !visited;
  Queue.add (start, 0) queue;

  while not (Queue.is_empty queue) do
    let node, dist = Queue.pop queue in

    let neighbors =
      match Hashtbl.find_opt edges node with
      | Some ns -> ns
      | None -> IntSet.empty
    in

    if IntSet.cardinal neighbors = 2 then result := (node, dist) :: !result;

    if IntSet.cardinal neighbors >= 2 && IntSet.cardinal neighbors <= 3 then
        IntSet.iter
        (fun neighbor ->
            if not (IntSet.mem neighbor !visited)  then (
            visited := IntSet.add neighbor !visited;
            Queue.add (neighbor, dist + 1) queue)
            )
        neighbors
  done;

  !result;;


let all_corners = bfs_find_corners all_edges first_corner;;

(* 
    now we know the distances of the corners to the starting corner
    Corner: 1219, Distance: 80
    Corner: 735, Distance: 40
    Corner: 1590, Distance: 40
    Corner: 464, Distance: 0

    so we can imply the structure isomorphic to

    464 - 1590
     |     |
    735 - 1219

    Starting from the 4 corners, we can uniquely triangule the anchor points

*)

let bfs_find_distances edges start anchors =
  let visited = ref IntSet.empty in
  let queue = Queue.create () in
  let result = ref [] in

  visited := IntSet.add start !visited;
  Queue.add (start, 0) queue;

  while not (Queue.is_empty queue) && List.length !result < IntSet.cardinal anchors do
    let node, dist = Queue.pop queue in

    if IntSet.mem node anchors then result := (node, dist) :: !result;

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

let corner_anchors = 
    [
        (464, (40,40));
        (735, (40,0));
        (1219, (40,40));
        (1590, (0,40))
    ]
    |> List.to_seq
    |> Hashtbl.of_seq;;

let corner_distances_anchor_1 = 
    List.sort
    (fun (a, _) (b, _) -> Int.compare a b)
    (bfs_find_distances all_edges 1 (IntSet.of_list [464; 1590; 735; 1219]));;

let corner_distances_anchor_2 = 
    List.sort
    (fun (a, _) (b, _) -> Int.compare a b)
    (bfs_find_distances all_edges 2 (IntSet.of_list [464; 1590; 735; 1219]));;

let corner_distances_anchor_3 = 
    List.sort
    (fun (a, _) (b, _) -> Int.compare a b)
    (bfs_find_distances all_edges 3 (IntSet.of_list [464; 1590; 735; 1219]));;

let corner_distances_anchor_target = 
    List.sort
    (fun (a, _) (b, _) -> Int.compare a b)
    (bfs_find_distances all_edges 2026 (IntSet.of_list [464; 1590; 735; 1219]));;

let first (a, b) = a
let second (a, b) = b


(* 

    Starting with the initial coordinates system

    464 - 1590
     |     |
    735 - 1219

    we can compare the displacements for the corner-derived coordinates with the provided coordinates and turn it 180 degrees:

    1219 - 735
     |      |
    1590 - 464

    We can also see that there's an offset, we can calculate this dynamically

*)

let n = m - 1;;

let da1 = second (List.nth corner_distances_anchor_1 2);;
let db1 = second (List.nth corner_distances_anchor_1 1);;

let x1 = (n + da1 - db1) / 2;;
let y1 = (da1 + db1 - n) / 2;;

let da2 = second (List.nth corner_distances_anchor_2 2);;
let db2 = second (List.nth corner_distances_anchor_2 1);;

let x2 = (n + da2 - db2) / 2;;
let y2 = (da2 + db2 - n) / 2;;

let da3 = second (List.nth corner_distances_anchor_3 2);;
let db3 = second (List.nth corner_distances_anchor_3 1);;

let x3 = (n + da3 - db3) / 2;;
let y3 = (da3 + db3 - n) / 2;;

let (dx, dy) = (47 - x1, 30 - y1);;

let da_target = second (List.nth corner_distances_anchor_target 2);;
let db_target = second (List.nth corner_distances_anchor_target 1);;

let x_target = dx + (n + da_target - db_target) / 2;;
let y_target = dy + (da_target + db_target - n) / 2;;

Printf.printf "Target coordinates: (%d, %d)\n" x_target y_target;;
