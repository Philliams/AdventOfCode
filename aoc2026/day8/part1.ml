let seed = "gncqthjs";;
let password_start = 1391;;
let password_length = 16;;

let rec random_generation seed n pass_start pass_len = 
    if String.length seed >= pass_len + pass_start then String.sub seed (pass_start-1) pass_len
    else
        let additive_portion = String.sub seed (n-1) n in
        let len = String.length additive_portion in
        let reversed = 
            String.init
            len
            (fun i -> additive_portion.[len - 1 - i])
        in
        let new_seed = seed ^ reversed in
        random_generation new_seed (n+1) pass_start pass_len

let result = random_generation seed 1 password_start password_length;;

print_endline result;;