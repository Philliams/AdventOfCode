let read_file filename =
    let file_path = Filename.concat
        (Filename.concat (Sys.getcwd ()) "day4") filename in
    In_channel.with_open_text file_path In_channel.input_all;;

let s : string = read_file "input.txt";;
let barcode =
  s
  |> String.split_on_char '\n'
  |> String.concat ""

let char_arrs = List.init (String.length barcode) (String.get barcode)

let rec cut_into_chunks lst n = 
    match lst with
        | [] -> []
        | l -> [List.take n l] @ (cut_into_chunks (List.drop n l) n)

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



let () = 
    let i = ref 1 in
    let flag = ref false in

    while !i <= List.length char_arrs && not !flag do
        flag := perform_wfc !i char_arrs;
        i := !i + 1
    done;

    Printf.printf "%d\n" (!i - 1);;