#!/bin/bash

# This script generates a DOT graph description of the workspace dependencies.

CRATES_DIR="crates"
# Get a list of all directories in the crates directory.
CRATES=$(ls -F $CRATES_DIR | grep / | sed 's/\///g')

echo "digraph G {"
echo "  rankdir=LR;"
echo "  node [shape=box, style=rounded];"

# First, declare all nodes
for crate in $CRATES; do
    echo "  \"$crate\";"
done

# Now, define the edges (dependencies)
for crate in $CRATES; do
    CARGO_TOML="$CRATES_DIR/$crate/Cargo.toml"
    if [ -f "$CARGO_TOML" ]; then
        # Extract dependencies that are also local crates by looking for lines with a 'path' attribute.
        # The dependency name is the first word on the line.
        DEPS=$(grep 'path = ' "$CARGO_TOML" | awk '{print $1}')

        for dep in $DEPS; do
            # Check if the dependency is in our list of crates to avoid external deps.
            if echo "$CRATES" | grep -q "^$dep$"; then
                echo "  \"$crate\" -> \"$dep\";"
            fi
        done
    fi
done

echo "}"
