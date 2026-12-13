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

let candidate_states = ref (IntSet.of_list [0]);;
let reached_states = ref (IntSet.empty);;

while not (IntSet.is_empty !candidate_states) do
  
    let combinations = cartesian_product commands (IntSet.to_list !candidate_states) in
    let new_states = compute_states combinations in
    let valid_states = IntSet.filter
        (fun x -> x < 10_000 && not (IntSet.mem x !reached_states))
        new_states
    in

    reached_states := IntSet.union !reached_states valid_states;
    candidate_states := valid_states

done

let sum_ = IntSet.fold ( + ) !reached_states 0;;

let () = Printf.printf "%d \n" sum_;;

