#!/bin/bash


if [ $# -ne 3 ]; then
    echo "Correct Usage: $0 <source_directory> <backup_directory> <file_extension>"
    exit 1
fi

SOURCE_DIR="$1"
BACKUP_DIR="$2"
EXT="$3"

if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: Source directory does not exist: $SOURCE_DIR"
    exit 1
fi

if [ ! -d "$BACKUP_DIR" ]; then
    mkdir -p "$BACKUP_DIR"
    if [ $? -ne 0 ]; then
        echo "ERROR: Backup directory could not be created: $BACKUP_DIR"
        exit 1
    fi
fi

shopt -s nullglob

FILES=( "$SOURCE_DIR"/*."$EXT" )

if [ ${#FILES[@]} -eq 0 ]; then
    echo "No files found with the mentioned extension .$EXT in $SOURCE_DIR"
    exit 0
fi

export BACKUP_COUNT=0
TOTAL_SIZE=0

echo "Files to be backed up:"
for f in "${FILES[@]}"; do
    if [ -f "$f" ]; then
        SIZE=$(stat -c %s "$f")
        NAME=$(basename "$f")
        echo "$NAME - $SIZE bytes"
    fi
done

for f in "${FILES[@]}"; do
    if [ -f "$f" ]; then
        NAME=$(basename "$f")
        DEST_FILE="$BACKUP_DIR/$NAME"

        if [ -f "$DEST_FILE" ]; then
            if [ "$DEST_FILE" -ot "$f" ]; then
                cp "$f" "$DEST_FILE"
                if [ $? -eq 0 ]; then
                    BACKUP_COUNT=$((BACKUP_COUNT + 1))
                    SIZE=$(stat -c %s "$f")
                    TOTAL_SIZE=$((TOTAL_SIZE + SIZE))
                fi
            fi
        else
            cp "$f" "$DEST_FILE"
            if [ $? -eq 0 ]; then
                BACKUP_COUNT=$((BACKUP_COUNT + 1))
                SIZE=$(stat -c %s "$f")
                TOTAL_SIZE=$((TOTAL_SIZE + SIZE))
            fi
        fi
    fi
done


REPORT_FILE="$BACKUP_DIR/backup_report.log"

{

    echo "Backup Summary Report"
    echo " "
    echo "Total files processed: ${#FILES[@]}"
    echo "Total files backed up: $BACKUP_COUNT"
    echo "Total size backed up: $TOTAL_SIZE bytes"
    echo "Backup directory: $BACKUP_DIR"
    echo "Date: $(date)"

} > "$REPORT_FILE"

echo "Backup completed. Report saved at: $REPORT_FILE"
