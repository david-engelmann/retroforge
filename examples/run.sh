#!/bin/sh
# Runs retroforge over the two example tapes and compares the proposal
# file it prints with examples/expected-proposals.json.
set -eu
cd "$(dirname "$0")/.."
cargo run --quiet -- propose examples/tapes | diff examples/expected-proposals.json -
echo "proposal file matches examples/expected-proposals.json"
