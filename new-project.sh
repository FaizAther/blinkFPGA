#!/usr/bin/env bash
# Create a new Go board Apio project.
# Usage: ./new-project.sh <project_name>
# Example: ./new-project.sh my_led

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PCF_SOURCE="$ROOT/template/go-board.pcf"

usage() {
    echo "Usage: $0 <project_name>"
    echo ""
    echo "  project_name   lowercase letters, numbers, underscores (e.g. my_led)"
    exit 1
}

to_pascal() {
    local name="$1"
    local part out=""
    IFS='_' read -ra parts <<< "$name"
    for part in "${parts[@]}"; do
        out+="$(tr '[:lower:]' '[:upper:]' <<< "${part:0:1}")${part:1}"
    done
    echo "$out"
}

[[ $# -eq 1 ]] || usage

PROJECT="$1"

if [[ ! "$PROJECT" =~ ^[a-z][a-z0-9_]*$ ]]; then
    echo "Error: invalid name '$PROJECT' (use lowercase letters, numbers, underscores; start with a letter)"
    exit 1
fi

MODULE="$(to_pascal "$PROJECT")"
DIR="$ROOT/$PROJECT"

if [[ -e "$DIR" ]]; then
    echo "Error: '$DIR' already exists"
    exit 1
fi

if [[ ! -f "$PCF_SOURCE" ]]; then
    echo "Error: missing template PCF at $PCF_SOURCE"
    exit 1
fi

mkdir -p "$DIR"
cp "$PCF_SOURCE" "$DIR/go-board.pcf"

cat > "$DIR/apio.ini" <<EOF
; Apio project configuration file.
; See https://fpgawars.github.io/apio/docs/project-file for details.

[env:default]
board = go-board
top-module = $MODULE
default-testbench = ${MODULE}_tb.v
EOF

cat > "$DIR/.gitignore" <<'EOF'
_build/
.DS_Store
*.bin
*.asc
*.vcd
.vscode/
EOF

cat > "$DIR/${MODULE}.v" <<EOF
//------------------------------------------------------------------
//-- $MODULE — Go board project
//------------------------------------------------------------------
\`default_nettype none

module $MODULE (
    input  CLK,   // 25 MHz
    input  SW1,
    output LED1
);

  assign LED1 = SW1;

endmodule
EOF

cat > "$DIR/${MODULE}_tb.v" <<EOF
//------------------------------------------------------------------
//-- Testbench for ${MODULE}.v
//------------------------------------------------------------------
\`default_nettype none
\`timescale 100 ns / 10 ns

module ${MODULE}_tb ();

  reg CLK = 0;
  always #0.5 CLK = ~CLK;

  reg SW1 = 0;
  wire LED1;

  $MODULE UUT (
      .CLK (CLK),
      .SW1 (SW1),
      .LED1(LED1)
  );

  initial begin
    \$dumpvars(0, ${MODULE}_tb);

    SW1 = 0;
    repeat (4) @(posedge CLK);
    if (LED1 !== 1'b0)
      \$fatal(1, "LED1 should be off when SW1 is off");

    SW1 = 1;
    repeat (4) @(posedge CLK);
    if (LED1 !== 1'b1)
      \$fatal(1, "LED1 should be on when SW1 is on");

    \$display("${MODULE}_tb: all checks passed");
    \$finish;
  end

endmodule
EOF

cat > "$DIR/README.md" <<EOF
# $PROJECT

Go board Apio project. Top module: \`$MODULE\` (\`${MODULE}.v\`).

## What it does

TODO — describe behavior.

## Commands

\`\`\`sh
source ../venv/bin/activate
cd $PROJECT
apio build
apio upload
apio test
apio sim
\`\`\`
EOF

chmod +x "$DIR" 2>/dev/null || true

echo "Created project: $DIR"
echo ""
echo "  Module:     $MODULE"
echo "  Design:     ${MODULE}.v"
echo "  Testbench:  ${MODULE}_tb.v"
echo ""
echo "Next steps:"
echo "  cd $PROJECT"
echo "  source ../venv/bin/activate"
echo "  apio build && apio upload"
