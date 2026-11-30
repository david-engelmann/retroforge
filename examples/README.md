# Examples

Two small tapes and a script that runs retroforge over them.

| File | What it holds |
|---|---|
| tapes/redo.json | One run where the agent repeats the same failing Bash call three times |
| tapes/rescue.json | One run where the operator steps in twice after Edit work |
| expected-proposals.json | The proposal file retroforge prints for the tapes directory |
| run.sh | Runs the command from a clone and compares its output with the expected file |

Run it from the repo root. The script builds the crate with cargo on its first run.

```console
$ ./examples/run.sh
proposal file matches examples/expected-proposals.json
```

The redo tape yields one rules edit for Bash, citing the second and third calls at seq 3 and seq 5. The rescue tape yields one rules edit for Edit, citing the two operator turns at seq 4 and seq 8. Both proposals share one period, which runs from the earliest tape start to the latest.

With the command installed, the same run is one line.

```console
$ retroforge propose examples/tapes -o proposals.json
$ diff examples/expected-proposals.json proposals.json && echo same
same
```
