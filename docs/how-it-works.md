# How it works

Retroforge runs one pass over a directory of tapes and writes one proposal file. The proposal file is the only thing it writes.

## Reading the directory

The propose command lists the directory, sorts the entries by name, and reads every file whose name ends in .json with at least one character before the dot, so a file named exactly .json is skipped. Each file must be a flighttape tape at format version 1.0. A file that fails to parse or fails the tape checks is excluded, and its reason goes to stderr as a line that starts with error and names the file. The run carries on with the tapes that remain. When no tape is left, nothing is written and the command exits 1.

Each tape is identified by its digest, a SHA-256 over its canonical form. Citations name tapes by this digest, so a tape keeps its identity when the file is renamed or reformatted. Two files holding the same tape count once.

## Redo moments

A redo moment is a tool call whose tool and input match an earlier call in the same tape, where a tool result marked as an error answered that earlier call before the later call was made. A matching call made before the error result arrives is not a redo. Inputs are compared in canonical form, so key order does not matter. The moment is recorded at the later call's seq.

When one tool collects two or more redo moments across the whole directory, retroforge emits one rules edit for that tool, with id rules-edit followed by the tool name. It cites every redo moment for the tool, each as a tool_call citation. When an id is already taken in the same file, the later proposal gets a dash and the first eight characters of its experiment id after the exp prefix appended, so exp-1234567890abcdef gives the suffix -12345678.

## Rescue moments

A rescue moment is an operator turn that arrives after the agent has acted. Only events whose sidechain field is exactly false count. An event marked as a sidechain, or one with no sidechain field at all, is skipped, even though the tape checks accept a missing field. The first user message in a tape is never a rescue. After that, a user message is a rescue when a tool call or an assistant message came between it and the previous user message. The rescue is attributed to the most recent tool call before it.

When one tool collects two or more rescue moments across the directory, retroforge emits one rules edit with id rules-edit-rescue followed by the tool name. It cites every rescue for the tool, each as a message citation. The same suffix rule applies when the id is already taken. A rescue with no earlier tool call cannot be attributed. It adds to an unattributed_rescues count in the document and produces no proposal.

## Period and registry stub

The period runs from the smallest run.started_at value among the loaded tapes to the largest. The values are compared as strings, not as instants, so the period follows time order only when every tape writes its start in UTC in the same format. A tape without a string started_at adds nothing, and when no tape has one, both ends are null. Every proposal carries a registry stub with that period as its baseline and an experiment id. The id is exp followed by the first 16 hex digits of a digest over the proposal's type, target, hunk, rationale, citations, and baseline period. The same input always gives the same id.

## Output

The document goes to stdout, or with -o to the named path. A file written with -o goes through a sibling temporary file and is then moved into place, so a failed write leaves the earlier file as it was. The command refuses an output path that names one of the loaded tapes. A file in the directory that was excluded is not protected by that check, so choose an output path outside the tapes directory. Every citation is checked against the loaded tapes before anything is written.

Proposal types in the file format are rules-edit, hook-change, and roster-note. The propose command emits rules-edit proposals today.
