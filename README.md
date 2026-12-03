# STAT 35500 Project

Analysis of strength, age and equipment in competitive powerlifting, using a random sample of 5,000 lifters from the [OpenPowerlifting](https://www.openpowerlifting.org/) dataset.

## Layout

| Path                       | Contents                                                                |
| -------------------------- | ----------------------------------------------------------------------- |
| `data/`                    | `opl_sample_5000.csv` (the sample), summary files, and `provenance.txt` |
| `R/prepare_data.R`         | Script that built the sample. **Do not re-run** (see below)             |
| `notebooks/analysis.ipynb` | The analysis (R kernel, base R only)                                    |
| `figures/`                 | Plots written by the notebook                                           |
| `report/`                  | `report.tex` and the compiled `report.pdf`                              |

## Running it

1. Open `notebooks/analysis.ipynb` with an R kernel (IRkernel).
2. Run all cells. The notebook reads only `data/opl_sample_5000.csv`.
3. Compile the report with LaTeX: `cd report && pdflatex report.tex` (run twice for cross-references).

## Important

- Base R only. No tidyverse or other analysis packages.
- The sample is fixed (`set.seed(355)`, snapshot `openpowerlifting-2026-11-28`). Re-running `R/prepare_data.R` downloads newer data and would change every number in the report.
