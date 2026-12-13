module IntSet = Set.Make(Int)


let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day7") filename in
    In_channel.with_open_text file_path In_channel.input_lines;;

let lines : string list = read_file "input.txt";;

let coord_lookup = lines |> List.map (
    fun s -> 
        let idx = String.index s ' ' in
        (String.sub s 0 idx, String.sub s idx (String.length s - idx))
    ) |> List.to_seq |> Hashtbl.of_seq;;

let memoization_table : (string, int * int) Hashtbl.t = Hashtbl.create 16;;

let contains_substring s sub_s =
  let re = Str.regexp_string sub_s in
  try
    ignore (Str.search_forward re s 0);
    true
  with Not_found -> false

let rec calculate_coords id coord_table mem_table =
    if Hashtbl.mem mem_table id then Hashtbl.find mem_table id
    else
        let s = Hashtbl.find coord_table id in
        let parts = String.split_on_char ' ' s in

        (* Printf.printf "PARTS |  %s\n" (String.concat ", " parts); *)

        if contains_substring s "at" then
            let str_coords = List.nth parts (List.length parts - 1) in
            let coords = String.split_on_char ',' str_coords in

            (* Printf.printf "COORDS %s\n" (String.concat ", " coords); *)

            let x = List.nth coords 0 |> int_of_string in
            let y = List.nth coords 1 |> int_of_string in

            Hashtbl.replace mem_table id (x, y);
            (x, y)

        else if contains_substring s "from" then
            let anchor = List.nth parts (List.length parts - 1) in
            let str_delta = List.nth parts 2 in
            let delta = String.split_on_char ',' str_delta in

            (* Printf.printf "DELTA %s\n" (String.concat ", " delta); *)

            let dx = List.nth delta 0 |> int_of_string in
            let dy = List.nth delta 1 |> int_of_string in

            let (x, y) = calculate_coords anchor coord_table mem_table in
            Hashtbl.replace mem_table id (x + dx, y + dy);
            (x + dx, y + dy)

        else if contains_substring s "between" then
            let anchor1 = List.nth parts (List.length parts - 1) in
            let anchor2 = List.nth parts (List.length parts - 3) in

            let (x1, y1) = calculate_coords anchor1 coord_table mem_table in
            let (x2, y2) = calculate_coords anchor2 coord_table mem_table in

            Hashtbl.replace mem_table id ((x1 + x2) / 2, (y1 + y2) / 2);
            ((x1 + x2) / 2, (y1 + y2) / 2)
        else
            (-1, -1)


(* let () =
    Hashtbl.iter
        (fun key value ->
            Printf.printf "%s -> %s\n" key value
        )
        coord_lookup;; *)

let (x, y) = calculate_coords "SHOVEL" coord_lookup memoization_table;;
let () = Printf.printf "(%d, %d)\n" x y;;