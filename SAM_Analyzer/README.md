# SAM Alignment Analyzer

A Bash script that parses one or more SAM files alongside an NCBI Assembly Report and produces a summary of read alignment statistics.

**Authors:** Sofía Velandia & Laura Stoma
**Course:** Programming class, October 2024

---

## Requirements

- Bash ≥ 4.0
- Standard Unix tools: `awk`, `grep`, `bc`, `column`

---

## Usage

```bash
bash sam_analyzer.sh file1.sam [file2.sam ...] assembly_report.txt
```

The script accepts one or more `.sam` files followed by exactly one `.txt` assembly report as the last argument.

**Single SAM file:**
```bash
bash sam_analyzer.sh sample.sam report.txt
```

**Multiple SAM files:**
```bash
bash sam_analyzer.sh sample1.sam sample2.sam sample3.sam report.txt
```

---

## Input Files

| Parameter | Format | Description |
|---|---|---|
| SAM file(s) | `.sam` | One or more SAM alignment files |
| Assembly Report | `.txt` | NCBI Assembly Report (tab-separated) |

> When multiple SAM files are provided, they are merged internally before processing. The original files are not modified.

---

## Output

Results are written to **`output.txt`** in the working directory. The file is created (or overwritten) each time the script runs.

The output contains the following sections:

**Header**
```
SAM Analysis Report
Generated: Mon Oct 14 10:23:01 UTC 2024
Input files: sample1.sam sample2.sam | report.txt
-----------------------------------
```

**A1 — Total reads**
Count of all non-header lines across all SAM files.
```
The total number of reads in SAMs files is: 120450
```

**A2 — Aligned reads**
Count of reads where FLAG bit 4 is not set (i.e. the read was successfully aligned).
```
The total aligned reads in SAMs file is: 118203
```

**A3 — Reads per chromosome**
A table cross-referencing the SAM reference names with the Assembly Report, showing accession number, chromosome name, and read count — sorted by accession.
```
ACC              CHR   COUNT
NC_000001.11     1     14302
NC_000002.12     2     11987
NC_000003.12     3     10451
...
```

**Runtime**
Total execution time of the script in seconds.
```
Total script runtime: 3.142 seconds
```

---

## Error Handling

The script will exit with a descriptive message if any of the following occur:

| Error | Message |
|---|---|
| Fewer than 2 arguments provided | `ERROR: we need ≥1 SAM and 1 Assembly Report` |
| A SAM file is missing or not `.sam` format | `ERROR: SAM missing or invalid: <filename>` |
| The report is missing or not `.txt` format | `ERROR: Assembly Report missing or invalid: <filename>` |

---

## Notes

- The temporary merged file `SAMCONTENT.sam` is created during execution and automatically deleted when the script finishes.
- If `output.txt` already exists in the directory, it will be overwritten.
- The script handles SAM files that use either chromosome names or accession numbers as reference identifiers in column 3.
