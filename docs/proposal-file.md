# The proposal file

The propose command writes one JSON object. Keys are sorted and the output is byte-identical for the same input directory and target. The example below is trimmed from the run in [the examples](../examples/README.md).

```json
{
  "period": {
    "from": "2026-02-02T10:00:00.000Z",
    "to": "2026-02-03T14:00:00.000Z"
  },
  "proposal_version": "1.0",
  "proposals": [
    {
      "citations": [
        {
          "kind": "tool_call",
          "seq": 3,
          "tape": "d52c684748be84934f81ee157c425c4596d935a3b9d189effe1b742bac3c967f"
        },
        {
          "kind": "tool_call",
          "seq": 5,
          "tape": "d52c684748be84934f81ee157c425c4596d935a3b9d189effe1b742bac3c967f"
        }
      ],
      "hunk": {
        "action": "add",
        "text": "Before calling Bash again after a failure, stop and read the error, then change the input or the approach. This run repeated a failed Bash call 2 times across the period."
      },
      "id": "rules-edit-Bash",
      "rationale": "Bash was called again with the same input after an error 2 times in the period, at the cited moments.",
      "registry": {
        "baseline_period": {
          "from": "2026-02-02T10:00:00.000Z",
          "to": "2026-02-03T14:00:00.000Z"
        },
        "experiment_id": "exp-7409cb3c9df5967f"
      },
      "target": "AGENTS.md",
      "type": "rules-edit"
    }
  ]
}
```

## Top level

| Field | Meaning |
|---|---|
| proposal_version | The format version, 1.0 |
| period | The smallest and largest run.started_at among the loaded tapes, compared as strings. It is always an object, and when no tape has a string started_at both from and to are null |
| proposals | The proposals, in a fixed order by tool name |
| unattributed_rescues | Present only when some operator turns had no earlier tool call to attribute them to |

## One proposal

| Field | Meaning |
|---|---|
| id | rules-edit or rules-edit-rescue followed by the tool name. A repeated id gets a dash and the first eight characters of its experiment id after the exp prefix, so exp-7409cb3c9df5967f gives -7409cb3c |
| type | rules-edit, hook-change, or roster-note. The propose command emits rules-edit today |
| target | The file the edit is meant for. AGENTS.md unless --target names another |
| hunk | The edit, as an action and its text. The propose command emits the add action |
| rationale | Why the edit is proposed, in one sentence |
| citations | Two or more tape moments, each with the tape digest, the event seq, and the event kind |
| registry | The experiment id and the baseline period, for the later touchstone join |

Every citation must resolve. Its tape digest names a loaded tape, and its seq names an event in that tape of the stated kind. A message citation must also name a user turn whose sidechain field is exactly false. When any citation fails this check, the run writes nothing, names each defect on stderr, and exits 1.
