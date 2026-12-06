let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day1") filename in
    In_channel.with_open_text file_path In_channel.input_lines



let lines : string list = read_file "input.txt"
let values : int list = List.map (fun x -> int_of_string x) lines
(* let values = [1; 2; 2; 3; 4; 4; 4; 4; 5; 6; 6] *)

let counts = List.fold_left
    (
        fun (table : (int, int) Hashtbl.t) x ->
            let count = Hashtbl.find_opt table x |> Option.value ~default:0 in
            Hashtbl.replace table x (count + 1);
        table
    )
    (Hashtbl.create 16)
    values;;

let pairs = counts |> Hashtbl.to_seq |> List.of_seq;;

(* only difference with part 1 is sorting vs reverse sorting on the counts *)
let sorted = List.sort (fun (a1, b1) (a2, b2) -> compare b1 b2) pairs;;

let bot_3 = List.take 3 sorted;;

let result = List.fold_left (fun acc (a, _) -> acc * a) 1 bot_3;;

print_int result;;
print_newline ();;


