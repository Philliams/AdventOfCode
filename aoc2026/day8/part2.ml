let seed = "gncqthjs";;
let hundred_trillion = 100_000_000_000_000;;
let password_start = 1391 + hundred_trillion;;
let password_length = 16;;

let rec random_generation seed n max_n = 
    if n = max_n then seed
    else
        let additive_portion = String.sub seed (n-1) n in
        let len = String.length additive_portion in
        let reversed = 
            String.init
            len
            (fun i -> additive_portion.[len - 1 - i])
        in
        let new_seed = seed ^ reversed in
        random_generation new_seed (n+1) max_n


let rec backtract seed exploded_seed pos = 

    let k = String.length seed in

    if pos < String.length exploded_seed then exploded_seed.[pos]
    else
        let m = pos - k in
        let n = (sqrt (8.0 *. (float_of_int m) +. 1.0) -. 1.0) /. 2.0 in
        (* m = n(n+1)/2 *)
        let a = n |> floor |> int_of_float in
        let b = a + 1 in


        (* 
            a(a+1)/ 2 <= n <= b(b+1)/2
            if the char is d from the end of the string,
            then it should also be d from the start of the previous block
        *)

        (* a char d from the end of the block should be d from the start of the prior recurse block *)
        let delta_from_end = b*(b+1)/2 - m - 1 in
        let new_pos = a + delta_from_end in

        backtract seed exploded_seed new_pos

let exploded_seed = random_generation seed 1 (String.length seed);;

let pass_indices = List.init password_length (fun x -> x + password_start - 1);;

let password_chars = List.map (fun i -> backtract seed exploded_seed i) pass_indices;;

let () = password_chars |> List.to_seq |> String.of_seq |> print_endline;;


(*  expected is `dceacbed` *)
