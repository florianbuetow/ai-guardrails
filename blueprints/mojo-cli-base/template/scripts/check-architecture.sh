#!/usr/bin/env bash
# Enforces the import direction main -> cli -> application -> domain for
# every package under src/. Each module must belong to exactly one layer:
#   src/<package>/domain.mojo       or src/<package>/domain/
#   src/<package>/application.mojo  or src/<package>/application/
#   src/<package>/cli.mojo          or src/<package>/cli/

set -euo pipefail

status=0

report() {
    printf "\033[0;31m✗ %s\033[0m\n" "$1" >&2
    status=1
}

# Prints the lines of $2 that import a module matching the regex $1.
imports_of() {
    grep -nE "^[[:space:]]*(from|import)[[:space:]]+($1)([[:space:].]|\$)" "$2"
}

shopt -s nullglob
init_files=(src/*/__init__.mojo)
if [ "${#init_files[@]}" -eq 0 ]; then
    report "no package found: expected src/<package>/__init__.mojo"
    exit "$status"
fi

io_modules='std\.(sys|os|io|file|pathlib|python|subprocess|tempfile)'

for init_file in "${init_files[@]}"; do
    package="$(basename "$(dirname "$init_file")")"
    module_list="$(find "src/$package" -name '*.mojo' | sort)"

    while IFS= read -r module; do
        relative="${module#"src/$package/"}"
        case "$relative" in
            __init__.mojo | domain.mojo | domain/*) forbidden="application cli" ;;
            application.mojo | application/*) forbidden="cli" ;;
            cli.mojo | cli/*) forbidden="" ;;
            *)
                report "$module belongs to no layer (expected domain, application or cli)"
                continue
                ;;
        esac

        if lines="$(grep -nE '^[[:space:]]*from[[:space:]]+\.' "$module")"; then
            report "$module uses a relative import; import through '$package.<layer>' instead"
            printf '%s\n' "$lines" >&2
        fi

        if lines="$(imports_of 'main' "$module")"; then
            report "$module imports the entry point"
            printf '%s\n' "$lines" >&2
        fi

        for layer in $forbidden; do
            if lines="$(imports_of "$package\\.$layer" "$module")"; then
                report "$module must not import the $layer layer"
                printf '%s\n' "$lines" >&2
            fi
            if lines="$(grep -nE "^[[:space:]]*from[[:space:]]+${package}[[:space:]]+import[[:space:]](.*[^A-Za-z0-9_])?${layer}([^A-Za-z0-9_]|\$)" "$module")"; then
                report "$module must not import the $layer layer"
                printf '%s\n' "$lines" >&2
            fi
        done

        case "$relative" in
            domain.mojo | domain/*)
                if lines="$(imports_of "$io_modules" "$module")"; then
                    report "$module is domain code and must not perform input or output"
                    printf '%s\n' "$lines" >&2
                fi
                ;;
        esac
    done <<<"$module_list"
done

exit "$status"
