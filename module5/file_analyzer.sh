#!/bin/bash

ERROR_LOG="errors.log"

log_error() {
    echo "$1" | tee -a "$ERROR_LOG" >&2
}

show_help() {
cat <<EOF
Usage: $0 [OPTIONS]

Options:
  -d <directory>   Directory to search recursively
  -f <file>        File to search directly
  -k <keyword>     Keyword to search
  --help           Display this help menu

Examples:
  $0 -d logs -k error
  $0 -f script.sh -k TODO
  $0 --help
EOF
}

search_directory() {
    local dir="$1"
    local keyword="$2"

    for item in "$dir"/*; do
        if [[ -d "$item" ]]; then
            search_directory "$item" "$keyword"
        elif [[ -f "$item" ]]; then
            if grep -q "$keyword" "$item"; then
                echo "Match found in file: $item"
            fi
        fi
    done
}

while getopts ":d:f:k:-:" opt; do
    case "$opt" in
        d) DIRECTORY="$OPTARG" ;;
        f) FILE="$OPTARG" ;;
        k) KEYWORD="$OPTARG" ;;
        -)
            case "$OPTARG" in
                help) show_help; exit 0 ;;
                *) log_error "Invalid option --$OPTARG"; exit 1 ;;
            esac ;;
        *) log_error "Invalid option -$OPTARG"; exit 1 ;;
    esac
done

if [[ $# -eq 0 ]]; then
    log_error "No arguments provided. Use --help."
    exit 1
fi

if [[ -z "$KEYWORD" || ! "$KEYWORD" =~ ^[a-zA-Z0-9_]+$ ]]; then
    log_error "Invalid or empty keyword."
    exit 1
fi

if [[ -n "$DIRECTORY" ]]; then
    if [[ ! -d "$DIRECTORY" ]]; then
        log_error "Directory does not exist: $DIRECTORY"
        exit 1
    fi
    search_directory "$DIRECTORY" "$KEYWORD"
    exit $?
fi

if [[ -n "$FILE" ]]; then
    if [[ ! -f "$FILE" ]]; then
        log_error "File does not exist: $FILE"
        exit 1
    fi
    grep "$KEYWORD" <<< "$(cat "$FILE")"
    exit $?
fi

