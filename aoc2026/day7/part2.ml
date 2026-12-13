module StrSet = Set.Make(String)

type coordinate_data =
  | Known of {x: int; y: int} (* c explicitely known*)
  | Delta of {anchor: string; offset: int * int} (* c = anchor + offset*)
  | Between of { l: string; r: string } (* c between a and b*)
  | Left of {m: string; r: string } (* c between a and b, but looking for a*)
  | Right of {l: string; m: string } (* c between a and b, but looking for b*)

let print_coordinate_data v = match v with
    | Known { x; y } -> Printf.printf "Known (%d, %d)\n" x y
    | Delta { anchor = s; offset = (dx, dy) } -> Printf.printf "Delta: anchor %s, offset (%d, %d)\n" s dx dy
    | Between { l = s1; r = s2 } -> Printf.printf "Between %s and %s\n" s1 s2
    | Left { m = s1; r = s2 } -> Printf.printf "Left: c=%s, b=%s\n" s1 s2
    | Right { l = s1; m = s2 } -> Printf.printf "Right: a=%s, c=%s\n" s1 s2;;

let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day7") filename in
    In_channel.with_open_text file_path In_channel.input_lines;;

let lines : string list = read_file "input.txt";;

let contains_substring s sub_s =
  let re = Str.regexp_string sub_s in
  try
    ignore (Str.search_forward re s 0);
    true
  with Not_found -> false

let parse_string_to_coordinate_data s coord_data_table = 

    let parts = String.split_on_char ' ' s in

    if contains_substring s "at" then

        let id = List.nth parts 0 in
        let str_coords = List.nth parts (List.length parts - 1) in
        let coords = String.split_on_char ',' str_coords in

        let x = List.nth coords 0 |> int_of_string in
        let y = List.nth coords 1 |> int_of_string in

        let existing_data = Hashtbl.find_opt coord_data_table id |> Option.value ~default:[] in
        Hashtbl.replace coord_data_table id (Known {x=x; y=y} :: existing_data)

    else if contains_substring s "from" then

        let a = List.nth parts 0 in
        let b = List.nth parts (List.length parts - 1) in

        let str_delta = List.nth parts 2 in
        let delta = String.split_on_char ',' str_delta in

        let dx = List.nth delta 0 |> int_of_string in
        let dy = List.nth delta 1 |> int_of_string in

        (* a = b + offset *)
        let existing_data_a = Hashtbl.find_opt coord_data_table a |> Option.value ~default:[] in
        Hashtbl.replace coord_data_table a (Delta {anchor=b; offset=(dx, dy)} :: existing_data_a);
        (* b = a - offset *)
        let existing_data_b = Hashtbl.find_opt coord_data_table b |> Option.value ~default:[] in
        Hashtbl.replace coord_data_table b (Delta {anchor=a; offset=(-dx, -dy)} :: existing_data_b);

    else if contains_substring s "between" then
        let c = List.nth parts 0 in
        let a = List.nth parts (List.length parts - 1) in
        let b = List.nth parts (List.length parts - 3) in
        
        (* c between a and b*)
        let existing_data_c = Hashtbl.find_opt coord_data_table c |> Option.value ~default:[] in
        Hashtbl.replace coord_data_table c (Between {l=a; r=b} :: existing_data_c);
        (* c between a and b, but looking for a*)
        let existing_data_a = Hashtbl.find_opt coord_data_table a |> Option.value ~default:[] in
        Hashtbl.replace coord_data_table a (Left {m=c; r=b} :: existing_data_a);
        (* c between a and b, but looking for b*)
        let existing_data_b = Hashtbl.find_opt coord_data_table b |> Option.value ~default:[] in
        Hashtbl.replace coord_data_table b (Right {l=a; m=c} :: existing_data_b)


let rec try_over_list f v = 
    match v with
    | [] -> failwith "no list elements succeeded"
    | x :: xs ->
        match f x with
        | result -> result
        | exception _ -> try_over_list f xs;;

let rec single_op_check coord_data coord_table mem_table visited =
    match coord_data with
    | Known { x; y } -> 
        (x, y)
    | Delta { anchor = s; offset = (dx, dy) } ->
        let (x, y) = if Hashtbl.mem mem_table s then 
            Hashtbl.find mem_table s
        else
            calculate_coords s coord_table mem_table visited
        in
        (x + dx, y + dy)
    | Between { l = s1; r = s2 } ->
        let (x1, y1) = if Hashtbl.mem mem_table s1 then 
            Hashtbl.find mem_table s1
        else
            calculate_coords s1 coord_table mem_table visited
        in
        let (x2, y2) = if Hashtbl.mem mem_table s2 then 
            Hashtbl.find mem_table s2
        else
            calculate_coords s2 coord_table mem_table visited
        in
        ((x1 + x2) / 2, (y1 + y2) / 2)
    | Left { m = s1; r = s2 } ->
        (* m = (r + l ) / 2 *)
        (* l = 2 * m - r*)
        let (x1, y1) = if Hashtbl.mem mem_table s1 then 
            Hashtbl.find mem_table s1
        else
            calculate_coords s1 coord_table mem_table visited
        in
        let (x2, y2) = if Hashtbl.mem mem_table s2 then 
            Hashtbl.find mem_table s2
        else
            calculate_coords s2 coord_table mem_table visited
        in
        (2 * x1 - x2, 2 * y1 - y2)
    | Right { l = s1; m = s2 } ->
        (* m = (r + l ) / 2 *)
        (* r = 2 * m - l*)
        let (x1, y1) = if Hashtbl.mem mem_table s1 then 
            Hashtbl.find mem_table s1
        else
            calculate_coords s1 coord_table mem_table visited
        in
        let (x2, y2) = if Hashtbl.mem mem_table s2 then 
            Hashtbl.find mem_table s2
        else
            calculate_coords s2 coord_table mem_table visited
        in
        (2 * x2 - x1, 2 * y2 - y1)

and calculate_coords id coord_table mem_table visited =
    if StrSet.mem id visited then failwith "loop"
    else if Hashtbl.mem mem_table id then Hashtbl.find mem_table id
    else
        (* let () = Printf.printf "ID=%s\n" id in *)
        let coord_datas = Hashtbl.find coord_table id in

        let (x, y) = match coord_datas with
            | [] -> failwith "no coord datas"
            | lst -> try_over_list (fun v -> single_op_check v coord_table mem_table (StrSet.add id visited)) lst
        in
        Hashtbl.replace mem_table id (x, y);
        (x, y);;


let coordinate_data_table : (string, coordinate_data list ) Hashtbl.t = Hashtbl.create 16;;
let memoization_table : (string, int * int) Hashtbl.t = Hashtbl.create 16;;

List.iter (fun s -> parse_string_to_coordinate_data s coordinate_data_table) lines;;

(* let () =
    Hashtbl.iter
        (fun key values ->
            Printf.printf "\n%s:\n" key;
            List.iter print_coordinate_data values
        )
        coordinate_data_table;; *)

Printf.printf "================ X \n";;

List.iter print_coordinate_data
    (Hashtbl.find coordinate_data_table "X");;

Printf.printf "================ FKN \n";;

List.iter print_coordinate_data
    (Hashtbl.find coordinate_data_table "FKN");;

Printf.printf "================ FSWWJM\n";;

List.iter print_coordinate_data
    (Hashtbl.find coordinate_data_table "FSWWJM");;

Printf.printf "================ VDQQCG\n";;

List.iter print_coordinate_data
    (Hashtbl.find coordinate_data_table "VDQQCG");;

(* 
    X -> Left: c=FKN, b=FSWWJM
*)

let (solx, soly) = calculate_coords "VDQQCG" coordinate_data_table memoization_table StrSet.empty;;
let () = Printf.printf "(%d, %d) \n" solx soly;;