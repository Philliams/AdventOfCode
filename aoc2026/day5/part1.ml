module IntSet = Set.Make(Int)

type command =
    | Digit of {v : int}
    | Mul of {v : int}
    | Div of {v : int}
    | Convert of {src: int; dest: int}
    | Octal
    | Backspace

(* let commands = [
    Digit {v = 1};
    Digit {v = 8};
    Mul {v = 6};
    Mul {v = 7};
    Div {v = 3};
    Convert {src=0; dest=5};
    Convert {src=1; dest=9};
    Octal;
    Backspace;
];; *)

(* let test_commands = [
    Digit {v=9};
    Mul {v=9};
    Div {v=2};
    Convert {src=1; dest=9};
    Octal;
    Backspace;
];; *)

let commands = [
    Digit {v = 1};
    Digit {v = 8};
    Mul {v = 6};
    Mul {v = 7};
    Div {v = 3};
    Convert {src=0; dest=5};
    Convert {src=1; dest=9};
    Octal;
    Backspace;
];;

let get_digits n =
    let rec f acc n = 
        if n = 0 then acc
        else 
            let d = n mod 10 in
            f (d :: acc) (n/10)
    in
    if n = 0 then [0]
    else f [] n;;

let digits_to_num digits = 
    let rec f acc digits = 
        match digits with
        | [] -> acc
        | h :: t -> f ((10 * acc) + h) t
    in
    f 0 digits;;

let apply_op op digits =
    match (op, digits) with
        | Digit {v}, d when digits_to_num d = 0 -> [v]
        | Digit {v}, d when digits_to_num d > 0 -> d @ [v]
        | Mul {v}, d -> get_digits (digits_to_num d * v)
        | Div {v}, d -> get_digits (digits_to_num d / v)
        | Convert {src; dest}, d -> List.map (fun x -> if x = src then dest else x) d
        | Octal, d -> get_digits (int_of_string (Printf.sprintf "%o" (digits_to_num d)))
        | Backspace, d -> 
            let k = List.length d in
            if k > 1 then List.take (k - 1) d
            else [0]
        | _ -> []

let string_of_command = function
    | Digit {v} -> Printf.sprintf "Digit %d" v
    | Mul {v} -> Printf.sprintf "Mul %d" v
    | Div {v} -> Printf.sprintf "Div %d" v
    | Convert {src; dest} -> Printf.sprintf "Convert %d to %d" src dest
    | Octal -> "Octal"
    | Backspace -> "Backspace";;

let cartesian_product xs ys =
  List.concat_map (fun x -> List.map (fun y -> (x, y)) ys) xs

let compute_states command_num_tuples = List.fold_left
    (
        fun acc (command, num) -> 
            IntSet.add
            (digits_to_num (apply_op command (get_digits num)))
            acc
    )
    IntSet.empty
    command_num_tuples

let union_all sets =
  List.fold_left IntSet.union IntSet.empty sets

let n = 100;;
let l = get_digits n;;
let m = digits_to_num l;;
(* 
Printf.printf "%d \n" n;;
List.iter (Printf.printf "%d ") l;;
Printf.printf "\n";;

Printf.printf "%d \n" m;; *)

let zero_move_states = IntSet.of_list [0];;

let one_move_combinations = cartesian_product commands (IntSet.to_list zero_move_states);;
let one_move_states = compute_states one_move_combinations;;

let two_move_combinations = cartesian_product commands (IntSet.to_list one_move_states);;
let two_move_states = compute_states two_move_combinations;;

let three_move_combinations = cartesian_product commands (IntSet.to_list two_move_states);;
let three_move_states = compute_states three_move_combinations;;

(* let () =
    List.iter
        (fun (cmd, state) ->
            let result =
                state
                |> get_digits
                |> apply_op cmd
                |> digits_to_num
            in
            Printf.printf "(%s, %d) -> %d\n"
                (string_of_command cmd)
                state
                result
        )
        one_move_combinations;; *)

(* let () =
    IntSet.iter (Printf.printf "%d ") one_move_states;
    print_newline ();;

let () =
    List.iter
        (fun (cmd, state) ->
            let result =
                state
                |> get_digits
                |> apply_op cmd
                |> digits_to_num
            in
            Printf.printf "(%s, %d) -> %d\n"
                (string_of_command cmd)
                state
                result
        )
        two_move_combinations;;

let () =
    IntSet.iter (Printf.printf "%d ") two_move_states;
    print_newline ();; *)
(* 
let () =
    IntSet.iter (Printf.printf "%d ") three_move_states;
    print_newline ();; *)

let all_states = union_all [zero_move_states; one_move_states; two_move_states; three_move_states];;

let sum_ = IntSet.fold ( + ) all_states 0;;

let () = Printf.printf "%d \n" sum_;;

