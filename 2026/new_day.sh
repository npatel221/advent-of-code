#!/usr/bin/env bash
set -euo pipefail

DAY=${1:?Usage: ./new_day.sh <day_number>}
YEAR=2026
DAY_PADDED=$(printf "%02d" "$DAY")
DIR="day${DAY}"
WORKSPACE_FILE="2026.code-workspace"
USER_AGENT="https://github.com by npatel221@gmail.com"

# Resolve session cookie early (needed for both title scraping and input download)
if [[ -n "${AOC_SESSION:-}" ]]; then
    SESSION="$AOC_SESSION"
elif [[ -f ".session" ]]; then
    SESSION=$(tr -d '[:space:]' < .session)
else
    echo "Error: Set AOC_SESSION or place your session cookie in a .session file." >&2
    exit 1
fi

# 1. Create the dayX directory
mkdir -p "$DIR"

# 2. Create main.cpp
if [[ ! -f "$DIR/main.cpp" ]]; then
    cat <<'EOF' > "$DIR/main.cpp"
#include <iostream>

int main(int argc, char* argv[])
{
    (void)argc;
    (void)argv;
    std::cout << "Hello, World!" << std::endl;
    return 0;
}
EOF
    echo "Created $DIR/main.cpp"
fi

# 3. Create CMakeLists.txt
if [[ ! -f "$DIR/CMakeLists.txt" ]]; then
    cat <<EOF > "$DIR/CMakeLists.txt"
add_executable(aoc2026_day${DAY_PADDED}
    main.cpp
)

target_link_libraries(aoc2026_day${DAY_PADDED}
    PRIVATE common
)
EOF
    echo "Created $DIR/CMakeLists.txt"
fi

# 4. Scrape puzzle title and create README.md
if [[ ! -f "$DIR/README.md" ]]; then
    PAGE_HTML=$(curl -fsSL -H "Cookie: session=${SESSION}" -H "User-Agent: ${USER_AGENT}" "https://adventofcode.com/${YEAR}/day/${DAY}" || true)

    TITLE=$(printf '%s' "$PAGE_HTML" | grep -oE '<h2>--- Day [0-9]+: .* ---</h2>' | sed -E 's/<h2>--- Day [0-9]+: (.*) ---<\/h2>/\1/' | head -n 1 || true)

    if [[ -z "$TITLE" ]]; then
        TITLE="<TITLE>"
        echo "Warning: Could not scrape puzzle title; using placeholder."
    fi

    cat <<EOF > "$DIR/README.md"
## Day ${DAY_PADDED}: ${TITLE}
**Time complexity:**

**Space complexity:**

**Solution:**

### Approach
- Part 1:
- Part 2:

### Concepts
EOF
    echo "Created $DIR/README.md (Title: ${TITLE})"
fi

# 5. Fetch puzzle input into dayX/input.txt
INPUT_FILE="$DIR/input.txt"
if [[ -f "$INPUT_FILE" ]]; then
    echo "Input already exists at $INPUT_FILE (skipping download)"
else
    curl -fsSL -H "Cookie: session=${SESSION}" -H "User-Agent: ${USER_AGENT}" "https://adventofcode.com/${YEAR}/day/${DAY}/input" -o "$INPUT_FILE"
    echo "Downloaded puzzle input to $INPUT_FILE"
fi

# 6. Register dayX in top-level CMakeLists.txt
if [[ -f "CMakeLists.txt" ]]; then
    if ! grep -qE "^add_subdirectory\(${DIR}\)" CMakeLists.txt; then
        echo "add_subdirectory(${DIR})" >> CMakeLists.txt
        echo "Added add_subdirectory(${DIR}) to CMakeLists.txt"
    else
        echo "add_subdirectory(${DIR}) already exists in CMakeLists.txt"
    fi
else
    echo "Warning: Top-level CMakeLists.txt not found."
fi

# 7. Add debug launch configuration to 2026.code-workspace
if [[ -f "$WORKSPACE_FILE" ]]; then
    python3 - "$WORKSPACE_FILE" "$DAY" "$DAY_PADDED" "$YEAR" <<'EOF'
import json
import re
import sys

ws_path, day, day_padded, year = sys.argv[1:5]
config_name = f"Day {day_padded} (Debug)"

with open(ws_path, "r", encoding="utf-8") as f:
    raw = f.read()

# Strip // line comments (outside of strings) and trailing commas for JSONC support
cleaned = re.sub(r'("(?:\\.|[^"\\])*")|//[^\n]*', lambda m: m.group(1) or "", raw)
cleaned = re.sub(r',(\s*[}\]])', r'\1', cleaned)

data = json.loads(cleaned)

launch = data.setdefault("launch", {"version": "0.2.0", "configurations": []})
configs = launch.setdefault("configurations", [])

if any(c.get("name") == config_name for c in configs):
    print(f"Launch config '{config_name}' already exists in {ws_path}")
else:
    configs.append({
        "name": config_name,
        "type": "cppdbg",
        "request": "launch",
        "program": f"${{workspaceFolder}}/build/bin/aoc{year}_day{day_padded}",
        "args": [
            f"${{workspaceFolder}}/day{day}/input.txt"
        ],
        "cwd": "${workspaceFolder}",
        "stopAtEntry": False,
        "externalConsole": False,
        "MIMode": "gdb",
        "setupCommands": [
            {
                "description": "Enable pretty-printing",
                "text": "-enable-pretty-printing",
                "ignoreFailures": True
            }
        ],
        "preLaunchTask": "Build Debug"
    })
    with open(ws_path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=4)
        f.write("\n")
    print(f"Added launch config '{config_name}' to {ws_path}")
EOF
else
    echo "Warning: ${WORKSPACE_FILE} not found."
fi