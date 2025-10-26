#!/bin/bash
# filepath: d:\Gg_ms_demo_app\microservices-demo\analyze_project.sh

# Set the target directory (use current directory if not specified)
TARGET_DIR="${1:-.}"

echo "=== Project Structure Analysis ==="
echo "Analyzing directory: $TARGET_DIR"
echo

# Function to format file sizes
format_size() {
    local size=$1
    if [ $size -ge 1073741824 ]; then
        echo "$(awk "BEGIN {printf \"%.2f\", $size/1073741824}") GB"
    elif [ $size -ge 1048576 ]; then
        echo "$(awk "BEGIN {printf \"%.2f\", $size/1048576}") MB"
    elif [ $size -ge 1024 ]; then
        echo "$(awk "BEGIN {printf \"%.2f\", $size/1024}") KB"
    else
        echo "$size bytes"
    fi
}

# 1. Count total files and directories
echo "--- File and Directory Counts ---"
total_dirs=$(find "$TARGET_DIR" -type d | wc -l)
total_files=$(find "$TARGET_DIR" -type f | wc -l)

echo "Total directories: $total_dirs"
echo "Total files: $total_files"
echo "Total items: $((total_dirs + total_files))"
echo

# 2. File type distribution
echo "--- File Type Distribution ---"
echo "Extension | Count | Total Size | Avg Size"
echo "---------+-------+-----------+----------"

# Create a temporary file for results
temp_file=$(mktemp)

# Get file extensions, count, and sizes
find "$TARGET_DIR" -type f | while read file; do
    # Extract extension (or mark as "no extension")
    filename=$(basename "$file")
    if [[ "$filename" == .* && ! "$filename" == *.* ]]; then
        # Hidden file without extension
        ext="hidden-no-ext"
    elif [[ "$filename" == *.* ]]; then
        ext=$(echo "$filename" | sed 's/.*\.//')
    else
        ext="no-ext"
    fi
    
    # Get file size
    size=$(stat -c %s "$file" 2>/dev/null || stat -f %z "$file" 2>/dev/null)
    
    # Append to temporary file: extension and size
    echo "$ext $size" >> "$temp_file"
done

# Process and display the results
sort "$temp_file" | awk '
{
    ext[$1]++
    size[$1] += $2
}
END {
    for (e in ext) {
        printf "%-9s | %5d | ", e, ext[e]
        
        # Format total size
        total = size[e]
        if (total >= 1073741824) {
            printf "%8.2f GB | ", total/1073741824
        } else if (total >= 1048576) {
            printf "%8.2f MB | ", total/1048576
        } else if (total >= 1024) {
            printf "%8.2f KB | ", total/1024
        } else {
            printf "%8d B  | ", total
        }
        
        # Average size
        avg = total / ext[e]
        if (avg >= 1048576) {
            printf "%8.2f MB\n", avg/1048576
        } else if (avg >= 1024) {
            printf "%8.2f KB\n", avg/1024
        } else {
            printf "%8d B\n", avg
        }
    }
}' | sort -n -k3 -r

# Clean up temporary file
rm "$temp_file"

echo
echo "=== Analysis Complete ==="
