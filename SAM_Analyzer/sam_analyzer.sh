#!/usr/bin/bash

# SAM Analyzer Script
# Code made by Sofía Velandia and Laura Stoma

# Definition of variables
REPORT=${@: -1}               # Report as last argument
SAMS=("${@:1:$#-1}")          # SAM files, all positions but not last one.

SAMCONTENT="SAMCONTENT.sam"   # Merged SAM (data to process)
OUTPUT="output.txt"           # Report/results
: > "$OUTPUT"                 # Truncate/create report
SECONDS=0                     # Initialize timer in seconds

script_start=$(date +%s.%3N)  # Time count at the beginning of the script

# Clean up temp file on exit
trap 'rm -f "$SAMCONTENT"' EXIT


# POSSIBLE INPUT ERRORS

# Definition of the 3 possible input errors
handle_missing_files()  { echo " ERROR: we need ≥1 SAM and 1 Assembly Report"; exit 1; }   # Not enough files, at least one SAM and one report
handle_invalid_sam()    { echo " ERROR: SAM missing or invalid: $1"; exit 1; }             # SAM file missing or wrong format
handle_invalid_report() { echo " ERROR: Assembly Report missing or invalid: $1"; exit 1; } # Assembly report missing or wrong format

# Verify that at least 2 files are provided (at least one SAM and one report)
if [ $# -lt 2 ]; then
  handle_missing_files
fi

# Verify that all SAM files are valid (exist and have .sam extension)
for f in "${SAMS[@]}"; do                                     # For all SAM files
  if [[ "$f" != *.sam || ! -f "$f" ]]; then                   # If the file is not .sam format or does not exist, output ERROR
    handle_invalid_sam "$f"
  fi
done

# Verify that the assembly report is valid (exist and have .txt extension)
if [[ "$REPORT" != *.txt || ! -f "$REPORT" ]]; then           # If the file is not .txt format or does not exist, output ERROR
  handle_invalid_report "$REPORT"
fi

# Merge SAM files into one SAMCONTENT for further work
cat "${SAMS[@]}" > "$SAMCONTENT"
echo " All SAM information has been merged into: $SAMCONTENT"
echo " All results will be output in the file output.txt in this directory"

# Add a header block to the output file
{
  echo "SAM Analysis Report"
  echo "Generated: $(date)"
  echo "Input files: ${SAMS[*]} | $REPORT"
  echo "-----------------------------------"
  echo ""
} >> "$OUTPUT"


# ANALYSIS 1. COUNT TOTAL READS.

total_reads=$(grep -v '^@' "$SAMCONTENT" | wc -l)   # Remove header lines beginning with @, then count remaining lines
echo "The total number of reads in SAMs files is: $total_reads" >> "$OUTPUT"
echo "" >> "$OUTPUT"                                 # Send result to output file


# ANALYSIS 2. COUNT OF ALIGNED READS.

aligned=$(grep -v '^@' "$SAMCONTENT" | awk '!and($2, 4)' | wc -l)   # Remove header lines, keep reads where FLAG bit 4 is not set (aligned reads), then count
echo "The total aligned reads in SAMs file is: $aligned" >> "$OUTPUT"
echo "" >> "$OUTPUT"                                                  # Send result to output file


# ANALYSIS 3. COUNT OF ALIGNED READS PER CHROMOSOME.

echo "The number of aligned reads per chromosome is:" >> "$OUTPUT"
echo "" >> "$OUTPUT"
{
  # Header is generated with the same pipeline as the data to ensure consistent formatting
  printf "ACC\tCHR\tCOUNT\n"

  awk -v FS="\t" -v OFS="\t" '
  # First file to read: Assembly Report (building maps)
    FNR==NR && $0!~/^#/ {
      acc2chr[$5]=$1        # For when SAM uses accessions
      chr2acc[$1]=$5        # For when SAM uses chromosomes
      next
    }

  # Second file to read: SAM file (count aligned reads)
    $0!~/^@/ && !and($2, 4) {
      counts[$3]++          # Count by RNAME (column 3)
    }

  # Output table
    END {
      for (k in counts) {
        if (k in acc2chr)      print k, acc2chr[k], counts[k];  # ACC, CHR, COUNT
        else if (k in chr2acc) print chr2acc[k], k, counts[k];  # ACC, CHR, COUNT
      }
    }
  ' "$REPORT" "$SAMCONTENT" | sort -k1,1                           # Read both files; sort by first column (ACC)
} | column -t -s $'\t' >> "$OUTPUT"                                 # Align columns using TAB; add to $OUTPUT


# Time

script_end=$(date +%s.%3N)                          # End of time counting
script_time=$(echo "$script_end - $script_start" | bc)  # Total running time
echo "" >> "$OUTPUT"                                # Add a blank line to the end of the output file
echo "Total script runtime: ${script_time} seconds" >> "$OUTPUT"   # Send result to output file
