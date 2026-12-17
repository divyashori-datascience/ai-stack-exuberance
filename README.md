# Where in the AI Stack Is the Exuberance?

GSADF bubble tests across five layers of the AI value chain, with consumer staples as a control.
Monthly US stock data, January 2015 – October 2026, analysed in R with `exuber`.

**Course:** Time Series Analysis in Finance (TSF01), HSLU MSc Applied Data Science & AI, autumn term 2026
**Authors:** Divya Shori, Michele Mogos
**Lecturers:** Thomas Ankenbrand, Denis Bieri

---

## Submission

| Required by the assessment | File |
|---|---|
| 1. Paper (5 pages of content) | [`final_reports/…_paper.pdf`](final_reports/Where_in_the_AI_stack_is_the_exuberance_paper.pdf) (source: [`…_paper.Rmd`](final_reports/Where_in_the_AI_stack_is_the_exuberance_paper.Rmd)) |
| 2. Presentation | [`final_reports/…_presentation.pptx`](final_reports/Where_in_the_AI_stack_is_the_exuberance_presentation.pptx) |
| 3. R script & data | Detailed analysis report [`final_reports/…_analysis.Rmd`](final_reports/Where_in_the_AI_stack_is_the_exuberance_analysis.Rmd) (→ [`.html`](final_reports/Where_in_the_AI_stack_is_the_exuberance_analysis.html)); scripts in [`R/`](R/) and [`run_all.R`](run_all.R); CSV data in [`data/`](data/) |
| 4. Team agreement | [`docs/Team_Agreement_Mogos_Shori.docx`](docs/Team_Agreement_Mogos_Shori.docx) |

---

## Contents

1. [Research Questions](#1-research-questions)
2. [Key Findings](#2-key-findings)
3. [Repository Structure](#3-repository-structure)
4. [Data](#4-data)
5. [Methodology](#5-methodology)
6. [How to Run](#6-how-to-run)
7. [Outputs](#7-outputs)
8. [Limitations](#8-limitations)
9. [References](#9-references)

---

## 1. Research Questions

Instead of asking whether "AI" as a whole is in a bubble, we test **which layer** of the AI value chain shows explosive price behaviour.

| | Question |
|---|---|
| **RQ1 — Where** | Is exuberance a single-stock story (Nvidia), a chips story, or spread across the whole value chain? |
| **RQ2 — Robustness** | Does the verdict survive changes in definition (log prices vs levels), critical values (wild bootstrap vs Monte Carlo), window (full vs post-ChatGPT) and market adjustment (raw vs relative to the S&P 500)? |
| **RQ3 — Timing** | If several layers are exuberant, in which order did their episodes start and end? |

**The five AI layers:**
- chips
- memory, storage & equipment
- cloud
- power & data centres
- software

**Control:** consumer staples, which should *not* be flagged.

---

## 2. Key Findings

Main setting: each layer relative to the S&P 500, log prices, wild-bootstrap critical values, Jan 2015 – Oct 2026.

| # | Finding |
|---|---|
| 1 | **Two layers are explosive at 5%:** memory, storage & equipment (GSADF 4.18 vs 3.39, Jan – Jun 2026) and power & data centres (3.53 vs 2.96, Aug 2023 – Jan 2025). Neither passes 1%. |
| 2 | **Chips, cloud and software are not explosive**, nor are the staples control and the S&P 500 itself. Nvidia is explosive only on raw price levels. |
| 3 | **Memory is robust:** 16 of 16 settings, and it survives removing any single stock. It is led by storage (Western Digital, Seagate). |
| 4 | **Power is fragile:** 9 of 16 settings, only relative to the market, and it loses significance without Vistra or Vertiv. |
| 5 | **The definition drives the verdict.** On price levels with Monte Carlo critical values, all 12 large AI-related stocks look explosive, Microsoft included. |
| 6 | **Simulation check:** Monte Carlo critical values wrongly flag up to 28.5% of bubble-free series when volatility shifts; the wild bootstrap at most 7%. |

Full results: the [scientific paper](final_reports/Where_in_the_AI_stack_is_the_exuberance_paper.pdf) and the [detailed analysis report](final_reports/Where_in_the_AI_stack_is_the_exuberance_analysis.html).

---

## 3. Repository Structure

```
ai-stack-exuberance/
│
├── README.md                        Project overview (this file)
├── run_all.R                        Runs the full pipeline end to end
│
├── final_reports/
│   ├── Where_in_the_AI_stack_is_the_exuberance_paper.Rmd      Scientific paper (source)
│   ├── Where_in_the_AI_stack_is_the_exuberance_paper.pdf      Scientific paper (5 pages)
│   ├── Where_in_the_AI_stack_is_the_exuberance_analysis.Rmd   Detailed analysis report (code + output)
│   ├── Where_in_the_AI_stack_is_the_exuberance_analysis.html  Detailed analysis report (knitted)
│   └── Where_in_the_AI_stack_is_the_exuberance_presentation.pptx   Slides
│
├── docs/
│   └── Team_Agreement_Mogos_Shori.docx   Team agreement
│
├── data/
│   ├── constituents.csv             49 stocks: layer, role, selection rationale
│   ├── benchmarks.csv               S&P 500 (SPY), ETF cross-checks, bridge stocks
│   ├── raw/
│   │   └── daily_adjusted.csv       Daily adjusted prices from Yahoo Finance
│   └── processed/
│       ├── monthly_prices.csv       Month-end prices
│       ├── weekly_prices.csv        Week-end prices
│       ├── layer_indices_monthly.csv
│       └── layer_indices_weekly.csv
│
├── R/
│   ├── 00_config.R                  Sample dates, window rules, seeds
│   ├── utils.R                      Index construction and GSADF helpers
│   ├── 01_download.R                Step 1 · Download prices
│   ├── 02_build_indices.R           Step 2 · Build equal-weighted layer indices
│   ├── 03_adf.R                     Step 3 · Standard ADF baseline
│   ├── 04_gsadf_main.R              Step 4 · MAIN: index-level GSADF + date-stamping
│   ├── 05_sensitivity_grid.R        Step 5 · 16-setting robustness grid
│   ├── 06_single_stocks.R           Step 6 · Individual stocks + leave-one-out
│   ├── 07_replication_weekly.R      Step 7 · Nvidia replication + weekly check
│   ├── 08_simulation.R              Step 8 · Size and power simulation
│   ├── 09_figures.R                 Step 9 · Figures
│   └── 10_paper_figures.R           Step 10 · Figures for the report
│
├── output/
│   ├── tables/                      All results as CSV
│   └── figures/                     Figures (PNG)
│
└── archive/
    ├── paper_draft_quarto.qmd       Earlier Quarto draft of the paper
    └── findings.md                  Earlier results write-up
```

---

## 4. Data

| Item | Detail |
|---|---|
| **Source** | Yahoo Finance (`quantmod`), daily adjusted closes |
| **Period** | January 2015 – October 2026 (T = 142 months) |
| **Universe** | 49 US-listed stocks across 5 AI layers + staples control (8–9 per layer) |
| **Benchmark** | S&P 500 (SPY) for market adjustment |
| **Cross-checks** | SMH, IGV, SKYY, XLP sector ETFs |

**Index construction**
- Each layer is an **equal-weighted index**, rebalanced monthly and rebased to 100 at January 2015.
- A stock enters from its first **full** month of trading.
- An index starts once at least 4 stocks have prices. All layers meet this from the start.
- Four of the five AI layers include **laggards** (e.g. Intel, IBM, Adobe) to limit hindsight bias; power & data centres has none.
- No single stock contributes more than 23% of any AI layer's return.

---

## 5. Methodology

| Step | Method | Purpose |
|---|---|---|
| Baseline | Left-tailed ADF on prices and returns | Confirm unit root in prices, stationary returns |
| **Main** | Right-tailed GSADF (Phillips, Shi & Yu 2015) | Test each layer for explosive behaviour |
| Date-stamping | BSADF sequence vs critical values | Date episodes, only where GSADF is significant at 5% |
| Critical values | Wild bootstrap (primary) and Monte Carlo | Wild bootstrap is robust to changing volatility |
| Robustness | Raw prices, 16-setting grid, lag 1, sector ETFs, all 49 stocks, leave-one-out, Nvidia replication, weekly data | Check the verdict is not an artefact or driven by few stocks |
| Validation | Simulation of random walks and bubbles | Measure false-alarm rate and detection power |

**Key settings**

| Parameter | Value |
|---|---|
| Main series | log(layer index ÷ S&P 500), fixed before any results |
| Minimum window | ⌊T(0.01 + 1.8/√T)⌋ → 22 months (full), 12 months (post-ChatGPT) |
| Minimum episode length | round(log T) → 5 months (full), 4 months (post-ChatGPT) |
| ADF lag | 0 (lag 1 as a robustness check) |
| Bootstrap draws | 999 wild bootstrap, 2,000 Monte Carlo |
| Significance | 5% |

---

## 6. How to Run

**Requirements:** R ≥ 4.3

```r
install.packages(c("exuber", "quantmod", "xts", "zoo", "dplyr", "tidyr", "readr",
                   "purrr", "tibble", "ggplot2", "urca", "scales", "jsonlite", "curl",
                   "rmarkdown", "bookdown", "knitr", "kableExtra"))
```

**Run from the repository root:**

```bash
# Option A — use the cached data (exact replication)
Rscript run_all.R --no-download

# Option B — download fresh data first
Rscript run_all.R
```

Runtime is about 30 minutes. Seeds are fixed, so results are reproducible.

**Knit the reports** (the paper needs a LaTeX installation, e.g. `tinytex::install_tinytex()`):

```r
rmarkdown::render("final_reports/Where_in_the_AI_stack_is_the_exuberance_analysis.Rmd")  # ~1 min, re-runs the main test live
rmarkdown::render("final_reports/Where_in_the_AI_stack_is_the_exuberance_paper.Rmd")
```

---

## 7. Outputs

| File | Content |
|---|---|
| `output/tables/gsadf_main.csv` | Main index-level results |
| `output/tables/episodes_main.csv` | Date-stamped explosive episodes |
| `output/tables/gsadf_grid.csv` | 16-setting sensitivity grid |
| `output/tables/gsadf_stocks.csv` | Individual-stock results |
| `output/tables/gsadf_leave_one_out.csv` | Leave-one-out results |
| `output/tables/replication_bridge.csv` | Nvidia / big-tech replication |
| `output/tables/simulation_size_power.csv` | Simulation results |
| `output/figures/` | Nine figures used in the paper, analysis report and slides |

---

## 8. Limitations

- **Survivorship bias:** Yahoo data exclude delisted firms.
- **Hindsight in selection:** stock lists were chosen in 2026; reduced by laggards in four of five AI layers.
- **Multiple testing:** six layers are tested, and neither explosive result passes the 1% level.
- **Market adjustment:** the S&P 500 itself holds large AI weights, so dividing by it may absorb part of the AI effect.
- **Short post-ChatGPT window:** with 47 months, the test has limited power to detect bubbles.
- **Weekly check:** uses Monte Carlo critical values only; the wild bootstrap was too slow at weekly frequency.
- **Date labels:** index dates show the first day of the month but refer to month-end prices.

---

## 9. References

- Basele, R. B., Phillips, P. C. B. & Shi, S. (2025). Speculative bubbles in the recent AI boom: Nasdaq and the Magnificent Seven. *Journal of Time Series Analysis*, 46(5), 814–828.
- Harvey, D. I., Leybourne, S. J., Sollis, R. & Taylor, A. M. R. (2016). Tests for explosive financial bubbles in the presence of non-stationary volatility. *Journal of Empirical Finance*, 38, 548–574.
- Phillips, P. C. B., Shi, S. & Yu, J. (2015). Testing for multiple bubbles: Historical episodes of exuberance and collapse in the S&P 500. *International Economic Review*, 56(4), 1043–1078.
- Vasilopoulos, K., Pavlidis, E. & Martínez-García, E. (2022). exuber: Recursive right-tailed unit root testing with R. *Journal of Statistical Software*, 103(10).

Full reference list: see the paper.
