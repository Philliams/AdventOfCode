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

let parse_string_to_coordinate_data all_nodes s coord_data_table = 

    let parts = String.split_on_char ' ' s in

    if contains_substring s "at" then

        let id = List.nth parts 0 in
        let str_coords = List.nth parts (List.length parts - 1) in
        let coords = String.split_on_char ',' str_coords in

        let x = List.nth coords 0 |> int_of_string in
        let y = List.nth coords 1 |> int_of_string in

        let existing_data = Hashtbl.find_opt coord_data_table id |> Option.value ~default:[] in
        Hashtbl.replace coord_data_table id (Known {x=x; y=y} :: existing_data);

        StrSet.add id all_nodes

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

        StrSet.union all_nodes (StrSet.of_list [a; b])

    else if contains_substring s "between" then
        let c = List.nth parts 0 in
        let a = List.nth parts (List.length parts - 1) in
        let b = List.nth parts (List.length parts - 3) in
        
        (* c between a and b*)
        let existing_data_c = Hashtbl.find_opt coord_data_table c |> Option.value ~default:[] in
        Hashtbl.replace coord_data_table c (Between {l=a; r=b} :: existing_data_c);

        StrSet.union all_nodes (StrSet.of_list [a; b; c])

    else
        all_nodes



let coordinate_data_table : (string, coordinate_data list ) Hashtbl.t = Hashtbl.create 16;;
let node_set =  List.fold_left
    (
        fun acc s -> parse_string_to_coordinate_data acc s coordinate_data_table
    )
    StrSet.empty
    lines;;

let sorted_list = StrSet.elements node_set;;


(* DISCLAIMER *)
(* Below is AI-generated code, getting the linear programming solver working in OCAML *)
(* was a huge pain on windows, so instead generating SMT-LIB files to upload to z3 *)

(* the logic itself is relatively straight-forward *)
(* known points give equality constraints such as x_i = known_x, y_i = known_y *)
(* delta constraints are similar x_i - x_j = known_delta, y_i - y_j = known_delta *)
(* the inbetween points work out to x_m = (x_l + x_r) / 2, y_m = (y_l + y_r) / 2 *)
(* The annoying part is exporting it to an LP format that can be used with an external solver *)

(* Generate variable names *)
let get_x node = Printf.sprintf "x_%s" node;;
let get_y node = Printf.sprintf "y_%s" node;;

(* SMT-LIB represents negative integers as (- n) *)
let smt_int n =
    let s = string_of_int n in
    if n < 0 then
        Printf.sprintf "(- %s)"
            (String.sub s 1 (String.length s - 1))
    else
        s;;


(* ==================== Generate constraints ==================== *)

let make_constraints node data =
    let x = get_x node in
    let y = get_y node in

    match data with

    (* x = px, y = py *)
    | Known {x = px; y = py} ->
        [
            Printf.sprintf "(assert (= %s %s))"
                x (smt_int px);

            Printf.sprintf "(assert (= %s %s))"
                y (smt_int py);
        ]

    (* node = anchor + offset *)
    | Delta {anchor; offset = (dx, dy)} ->
        [
            Printf.sprintf "(assert (= %s (+ %s %s)))"
                x (get_x anchor) (smt_int dx);

            Printf.sprintf "(assert (= %s (+ %s %s)))"
                y (get_y anchor) (smt_int dy);
        ]

    (* 2 * node = left + right *)
    | Between {l; r} ->
        [
            Printf.sprintf "(assert (= (* 2 %s) (+ %s %s)))"
                x (get_x l) (get_x r);

            Printf.sprintf "(assert (= (* 2 %s) (+ %s %s)))"
                y (get_y l) (get_y r);
        ]

    (* node + right = 2 * midpoint *)
    | Left {m; r} ->
        [
            Printf.sprintf "(assert (= (+ %s %s) (* 2 %s)))"
                x (get_x r) (get_x m);

            Printf.sprintf "(assert (= (+ %s %s) (* 2 %s)))"
                y (get_y r) (get_y m);
        ]

    (* left + node = 2 * midpoint *)
    | Right {l; m} ->
        [
            Printf.sprintf "(assert (= (+ %s %s) (* 2 %s)))"
                (get_x l) x (get_x m);

            Printf.sprintf "(assert (= (+ %s %s) (* 2 %s)))"
                (get_y l) y (get_y m);
        ];;


let constraints =
    List.concat_map
        (fun node ->
            let data =
                Hashtbl.find_opt coordinate_data_table node
                |> Option.value ~default:[]
            in
            List.concat_map (make_constraints node) data
        )
        sorted_list;;


(* ==================== Declare decision variables ==================== *)

let declarations =
    List.concat_map
        (fun node ->
            [
                Printf.sprintf "(declare-const %s Int)"
                    (get_x node);

                Printf.sprintf "(declare-const %s Int)"
                    (get_y node);
            ]
        )
        sorted_list;;


(* ==================== Construct SMT-LIB program ==================== *)

let smt_program =
    String.concat "\n"
        (
            [
                "(set-logic QF_LIA)";
                "(set-option :produce-models true)";
                "";

                Printf.sprintf "; Number of nodes: %d"
                    (StrSet.cardinal node_set);

                Printf.sprintf "; Number of constraints: %d"
                    (List.length constraints);

                "";
                "; Variable declarations";
            ]

            @ declarations

            @ [""; "; Coordinate constraints"]

            @ constraints

            @ [
                "";
                "; Solve the constraint system";
                "(check-sat)";
                "(get-model)";
            ]
        );;


(* ==================== Output ==================== *)


let out_file = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day7") "coordinates.smt2";;

(* Export the formulation to a file *)
let () =
    Out_channel.with_open_text out_file
        (fun out ->
            output_string out smt_program;
            output_char out '\n'
        );;

(* Z3 solver gives *)
(* SMT-LIB 2 script *)
let (xsol, ysol) = (11005, 11361);;
let () = Printf.printf "Solution: (%d, %d)\n" xsol ysol;;
