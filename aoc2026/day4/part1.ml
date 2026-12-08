let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day4") filename in
    In_channel.with_open_text file_path In_channel.input_lines;;

let lines : string list = read_file "input.txt";;
let char_arrs = List.map (fun s -> List.init (String.length s) (String.get s)) lines

let rec divisors i n =
    if i * i <= n then
        if n mod i = 0 then
            if i != n / i then
                (divisors (i+1) n) @ [i; n/i]
            else
                (divisors (i+1) n) @ [i]
        else
            (divisors (i+1) n)
    else
        []

let rec cut_into_chunks lst n = 
    match lst with
        | [] -> []
        | l -> [List.take n l] @ (cut_into_chunks (List.drop n l) n)

let get_all_divisors n = List.sort Int.compare (divisors 1 n);;

let get_all_chunk_sizes n = List.init n (fun x -> x + 1);;

let wave_function_collapse arr1 arr2 = 

    let m = List.length arr1 in
    let n = List.length arr2 in

    let arr =
        if m = n then
            List.combine arr1 arr2
        else
            let max_len = max m n in
            let v1 = arr1 @ List.init (max_len - m) (fun _ -> '?') in
            let v2 = arr2 @ List.init (max_len - n) (fun _ -> '?') in
            List.combine v1 v2
    in

    let valid_combos = List.map (
        fun (a, b) ->
            if a = b then
                a
            else if a = '?' then
                b
            else if b = '?' then
                a
            else
                '!'
    ) arr in
    valid_combos


let perform_wfc n char_arr = 
    let chunks = cut_into_chunks char_arr n in
    let result = List.fold_left wave_function_collapse (List.init n (fun _ -> '?')) chunks in
    let code_str = result |> List.to_seq |> String.of_seq in
    not (String.contains code_str '!');;


let print_int_list_list lst =
  List.iter (fun inner ->
    List.iter (Printf.printf "%c ") inner;
    print_newline ()
  ) lst;;



let code_sizes = List.map (fun arr -> (arr, List.length arr)) char_arrs;;
let code_divisors = List.map (fun (arr, len) -> (arr, len, (get_all_chunk_sizes len))) code_sizes;;
let code_wave_function_collapse = List.map
    (
        fun (arr, len, divisors) ->
            List.map
            (
                fun div -> (div, (perform_wfc div arr))
            )
            divisors
    )
    code_divisors;;

let smallest_valid_pattern = List.map
    (
        fun result ->
            let filtered = List.filter
                (fun (_, flag) -> flag)
                result in
            let div, _ = List.nth filtered 0 in
            div
    )
    code_wave_function_collapse;;

let total = List.fold_left
    ( + )
    0
    smallest_valid_pattern;;

Printf.printf "%d\n" total;;