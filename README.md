# max-clique-mips

A **maximum clique finder** written in MIPS assembly. The program reads a graph's
adjacency matrix from a file, brute-force searches every vertex subset to find the
largest [clique](https://en.wikipedia.org/wiki/Clique_(graph_theory)) (a set of
vertices that are all mutually connected), and writes the result to an output file.

> Author: Omar Takhman (1230002)

## How it works

1. Prompts for an **input file name** and reads the adjacency matrix from it.
2. Parses a `5 x 5` adjacency matrix (skipping the header row and row labels).
3. Enumerates all `2^5` vertex subsets. For each subset of size ≥ 2 it checks
   whether every pair of vertices is connected — i.e. whether the subset forms a
   clique — and keeps track of the largest clique found.
4. Prompts for an **output file name** and writes the maximum clique size and its
   vertices (or `No cliques detected`).

The search is **brute force** over all subsets, so it is intended for the small,
fixed `5 x 5` graph used in this project.

## Requirements

- The [MARS MIPS simulator](http://courses.missouristate.edu/kenvollmar/mars/)
  (`Mars4_5.jar`). It is **not** included in this repo — download it separately.
- Java (to run the `.jar`).

## Running it

1. Place `Mars4_5.jar`, `project.asm`, and your input file in the same folder.
2. Open `project.asm` in MARS, assemble, and run — or from the command line:

   ```sh
   java -jar Mars4_5.jar project.asm
   ```

3. When prompted, enter the input file name (e.g. `input.txt`) and then the
   output file name (e.g. `output.txt`).

> **Note:** the input and output files must be in the same directory as
> `Mars4_5.jar`.

## Input format

The first row is a header (column indices) and the first column of each row is a
row label — both are ignored by the parser. The remaining values form the
adjacency matrix, where `1` means the two vertices are connected and `0` means
they are not.

Example (`input.txt`) — a fully connected graph of 5 vertices:

```
0 1 2 3 4
0 1 1 1 1 1
1 1 0 1 1 1
2 1 1 0 1 1
3 1 1 1 0 1
4 1 1 1 1 0
```

## Output format

Example (`output.txt`) for the input above:

```
Maximum clique size: 5
Vertices in maximum clique: 0 1 2 3 4
```

If no clique of size ≥ 2 exists, the program writes `No cliques detected`.

## Files

| File          | Description                                  |
| ------------- | -------------------------------------------- |
| `project.asm` | The MIPS assembly source.                    |
| `input.txt`   | Example input (adjacency matrix).            |
| `output.txt`  | Example output for the input above.          |
| `arch.pdf`    | Assignment brief.                            |
