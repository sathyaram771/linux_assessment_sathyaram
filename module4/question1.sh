#!/bin/bash

if [ $# -ne 1 ]; then
    echo "Usage: $0 input.txt"
    exit 1
fi

INPUT_FILE="$1"
OUTPUT_FILE="output.txt"

# Clear output file
> "$OUTPUT_FILE"

frame_time=""
fc_type=""
fc_subtype=""

while IFS= read -r line; do

    if [[ "$line" == *'"frame.time"'* ]]; then
        frame_time=$(echo "$line" | sed -E 's/.*"frame.time": ?"([^"]+)".*/\1/')
    fi

    if [[ "$line" == *'"wlan.fc.type"'* ]]; then
        fc_type=$(echo "$line" | sed -E 's/.*"wlan.fc.type": ?"([^"]+)".*/\1/')
    fi

    if [[ "$line" == *'"wlan.fc.subtype"'* ]]; then
        fc_subtype=$(echo "$line" | sed -E 's/.*"wlan.fc.subtype": ?"([^"]+)".*/\1/')
    fi

    # Once all three values are collected, write to output
    if [[ -n "$frame_time" && -n "$fc_type" && -n "$fc_subtype" ]]; then
        {
            echo "\"frame.time\": \"$frame_time\","
            echo "\"wlan.fc.type\": \"$fc_type\","
            echo "\"wlan.fc.subtype\": \"$fc_subtype\","
        } >> "$OUTPUT_FILE"

        frame_time=""
        fc_type=""
        fc_subtype=""
    fi

done < "$INPUT_FILE"

echo "Extraction completed. Output written to $OUTPUT_FILE"

