from pathlib import Path

import itertools
from typing import Dict, Generator, List, Optional, Set, Tuple

import utils

import numpy as np

from abc import ABC, abstractmethod

CROSS = np.array([
    [0, 1, 0],
    [1, 1, 1],
    [0, 1, 0]
])

VLINE = np.array([
    [1, 1, 1, 1],
])

HLINE = np.array([
    [1],
    [1],
    [1],
    [1]
])

CORNER = np.array([
    [1, 0, 0],
    [1, 0, 0],
    [1, 1, 1]
])

SQUARE = np.array([
    [1, 1],
    [1, 1]
])

def check_overlap(mask, stack_state, pos) -> bool:
    x1, y1 = pos
    width, height = mask.shape
    x2, y2 = x1 + width, y1 + height

    return not np.logical_and(mask, stack_state[x1:x2, y1:y2]).any()

def copy_to_stack(mask, stack_state, pos) -> np.ndarray:
    x1, y1 = pos
    width, height = mask.shape
    x2, y2 = x1 + width, y1 + height

    stack_state[x1:x2, y1:y2] = mask + stack_state[x1:x2, y1:y2]

    return stack_state

def find_first_occurence(values):
    n = len(values)
    for i, v in enumerate(reversed(values)):
        if v:
            return n - i
    return -1

def play_game(stack_state, move_generator, piece_sequence, num_blocks):
    
    width, height = stack_state.shape
    x, y = (2, 3) # start at x=2 and 3 squares above bottom, hence y=3

    starting_stack = stack_state.copy()

    piece = piece_sequence[0]
    num_pieces = len(piece_sequence)
    piece_idx = 0

    block_count = 0
    cycle_height = 0

    state_cache = {}

    while block_count < num_blocks:

        if block_count % 1_000 == 0:
            print(block_count)

        move = next(move_generator)

        if move == "<":
            if x > 0:
                can_move_left = check_overlap(piece, stack_state, (x - 1, y))
                if can_move_left:
                    x -= 1
        elif move == ">":
            if x + piece.shape[0] < width:
                can_move_right = check_overlap(piece, stack_state, (x + 1, y))
                if can_move_right:
                    x += 1
        
        can_move_down = (y > 0) and check_overlap(piece, stack_state, (x, y - 1))

        if can_move_down:
            y -= 1
        else:
            stack_state = copy_to_stack(piece, stack_state, (x, y))
            piece_idx = (piece_idx + 1) % num_pieces
            piece = piece_sequence[piece_idx]

            max_height = max([find_first_occurence(col == 1) for col in stack_state])
            y = max_height + 3
            x = 2

            # need to maintain 3 rows for lateral movement + 3 rows for max mask height
            num_new_rows = max(7 - (stack_state.shape[1] - max_height), 0) 
            if num_new_rows > 0:
                new_rows = np.zeros((stack_state.shape[0], num_new_rows))
                stack_state = np.append(stack_state, new_rows, axis=1)

            block_count += 1

            # state = (*stack_state[:, max_height - 1].tolist(), piece_idx, move)

            # if state in state_cache:
            #     state_block_count, state_max_height = state_cache[state]

            #     total_height = state_max_height * (num_blocks // state_block_count)
            #     cycle_height += total_height
            #     num_blocks =  num_blocks % state_block_count
            #     stack_state = starting_stack
            #     x, y = (2, 3)

            # else:
            #     state_cache[state] = (block_count, max_height)

    return stack_state
            

def render_stack(stack_state: np.ndarray) -> str:
    """
    Render tetris stack for visualization

    :param stack_state: Current state of stacked tetrominoes
    :type stack_state: np.ndarray

    :return: A rendered representation of the stack
    :rtype: str
    """
    render = np.full(stack_state.shape, "")
    render[stack_state == 0] = "."
    render[stack_state == 1] = "#"
    render[stack_state == -1] = "@"

    return "\n".join(reversed(["".join(render[:, i]) for i in range(render.shape[1])]))

def move_generator(moves):
    i = 0
    n = len(moves)
    while True:
        yield moves[i]
        i = (i + 1) % n

if __name__ == "__main__":
    raw_data = utils.get_raw_data(Path(__file__).with_name("input.txt"))
    actual_seq = move_generator(raw_data)

    game_width = 7
    starting_height = 7

    initial_stack = np.zeros((game_width, starting_height))
    pieces = [HLINE, CROSS, CORNER, VLINE, SQUARE]
    num_blocks = 2022

    result = play_game(initial_stack, actual_seq, pieces, num_blocks)

    max_height = max([find_first_occurence(col == 1) for col in result])
    print(f"The height of the tower is {max_height}")

    num_blocks = 1_000_000_000_000
    initial_stack = np.zeros((game_width, starting_height))
    result = play_game(initial_stack, actual_seq, pieces, num_blocks)
    max_height = max([find_first_occurence(col == 1) for col in result])
    print(f"The height of the tower is {max_height}")