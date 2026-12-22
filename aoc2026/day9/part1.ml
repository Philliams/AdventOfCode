module IntSet = Set.Make(Int)

type node = {
    degree : int;
    (* l : node option;
    r : node option;
    u : node option;
    d : node option; *)
    x : int;
    y : int;
    n_type : char;
};;

let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day9") filename in
    In_channel.with_open_text file_path In_channel.input_lines;;

let lines : string list = read_file "test_input_1.txt";;

let grid : (int * int, char) Hashtbl.t = Hashtbl.create 64;;
let graph : (int * int, node) Hashtbl.t = Hashtbl.create 64;;

List.iteri
    (fun i line ->
        let chars = List.init (String.length line) (String.get line) in
        List.iteri
            (fun j c -> 
                if c <> '#' then Hashtbl.replace grid (i, j) c 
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

        if degree = 2 then

            let node_type = (
                if is_l && is_r then '-'
                else if is_l && is_u then 'J' (* J is correct *)
                else if is_l && is_d then 'L'
                else if is_r && is_u then '7' (* swapped the L and 7*)
                else if is_r && is_d then 'F' (* F is correct *)
                else if is_d && is_u then '|'
                else '.'
            ) in
            
            Printf.printf
            "(%d, %d): degree=%d, original=%c, inferred=%c, l=%b, r=%b, u=%b, d=%b\n"
            i j degree c node_type is_l is_r is_u is_d;

            Hashtbl.replace graph (i, j) {
                degree = degree;
                n_type = node_type;
                x = i;
                y = j;
            };
        else
            Hashtbl.replace graph (i, j) {
                degree = degree;
                n_type = c;
                x = i;
                y = j;
            };
    )
    grid;;

let update_table table = 

    Hashtbl.fold
        ( fun (i, j) n acc ->

            if n.n_type <> '.' then
                acc
            else
                let l = Hashtbl.find_opt grid (i - 1, j) in
                let r = Hashtbl.find_opt grid (i + 1, j) in
                let u = Hashtbl.find_opt grid (i, j - 1) in
                let d = Hashtbl.find_opt grid (i, j + 1) in

                let n_u = Option.value u ~default:'.' in
                let n_d = Option.value d ~default:'.' in
                let n_r = Option.value r ~default:'.' in
                let n_l = Option.value l ~default:'.' in

                let node_type = (
                    if n_l <> '.' && n_r <> '.' then '-'
                    else if n_l <> '.' && n_u <> '.' then 'J'
                    else if n_l <> '.' && n_d <> '.' then 'L' (* swapped L and 7*)
                    else if n_r <> '.' && n_u <> '.' then '7'
                    else if n_r <> '.' && n_d <> '.' then 'F'
                    else if n_d <> '.' && n_u <> '.' then '|'
                    else '.'
                ) in

                if node_type <> '.' then
                    (
                    Hashtbl.replace graph (i, j) {
                        degree = n.degree;
                        n_type = node_type;
                        x = n.x;
                        y = n.y;
                    };
                    
                    true
                    )
                else
                    acc


        )
        table
        false;;
    

while update_table graph do () done;;

(* the printing works properly   *)

let print_time_lookup c = 
    if c = '|' then 2
    else if c = '-' then 3
    else if c = 'F' then 5
    else if c = '7' then 7
    else if c = 'L' then 11
    else if c = 'J' then 13
    else -1

let total_print_time = Hashtbl.fold
    (
        fun (i, j) node acc -> 
            let increment = (print_time_lookup node.n_type) * (1 * (node.y + 1) + 1_000 * node.x) in
            acc + increment

    )
    graph
    0;;

List.iter print_endline lines;;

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
                match Hashtbl.find_opt graph (i, j) with
                | Some n -> print_char n.n_type
                | None -> print_char '#'
            )
            line;
        print_newline ()
    )
    lines;;

Printf.printf "%d\n" total_print_time;;