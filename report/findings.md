# Where in the AI stack is the exuberance? — Findings

*Mogos Michele · Shori Divya · TSAF F2026 · data: Yahoo Finance adjusted prices, Jan 2015 – Oct 2026, monthly (T = 142)*

> All numbers are produced by the scripts in `R/` and stored in `output/tables/`. Stars: \* 10%, \*\* 5%, \*\*\* 1%.
> **Main setting** (fixed in the feasibility study, 20 Nov 2026, before results) = log(layer index / S&P 500) · full sample · ADF lag 0 · wild-bootstrap critical values. Raw log prices are the first robustness check.
> Words: *explosive* = a statistical result of the test; *exuberance* = our interpretation; *bubble* = only when referring to the literature or the public debate. GSADF detects explosive price paths; it cannot by itself tell a bubble from explosive fundamentals.
> Decisions and their reasons: [`docs/decisions_log.md`](../docs/decisions_log.md).

---

## 0. Data and index construction

- **Universe.** 49 US-listed stocks in five AI layers plus a consumer-staples control (8–9 per layer), chosen by business line: *core* firms whose main business is the layer's AI-relevant product, and *laggards* with weak AI exposure, included against hindsight bias (QCOM, INTC; TER; IBM, AKAM, DOCN; ADBE; none in power). Constituents, role and rationale: `data/constituents.csv`; first month in each index: `constituents_appendix.csv`.
- **Equal-weighted indices.** Equal-weighted monthly simple returns, rebalanced monthly, rebased to 100 at January 2015. A stock enters from its first *full* month of trading; an index needs ≥ 4 priced constituents.
- **Coverage check (passed).** Every layer has ≥ 4 stocks from the sample start: chips 7, memory/equipment 8, cloud 7, power & DC 5, software 5, staples 8 (`coverage.csv`).
- **Concentration check** (share of a layer's cumulative arithmetic return, `contributions.csv`):
  - Full sample: no stock contributes more than 23% to any AI layer (largest: AMD and NVDA in chips, 22% each).
  - Post-ChatGPT: the most concentrated AI layers are software (PLTR 32%) and power & DC (VRT 28%).
  - Memory/equipment is the least concentrated AI layer (largest: MU, 15% full sample, 19% post-ChatGPT).
- **Market adjustment.** Each index is divided by the S&P 500 (SPY, adjusted, so dividends enter both sides), both rebased to 100 at the start of the window.

![AI-layer indices relative to the S&P 500 (Jan 2015 = 100, log scale).](../output/figures/01_layer_indices.png)

## 1. Baseline: standard ADF (lecture 1)

- Log prices of every AI layer and of SPY have a unit root (trend ADF does not reject at 5%). Log returns are stationary (τ between −7.6 and −10.9).
- Staples are trend-stationary at 5% (τ = −3.62).
- Residuals of the lag-0 Dickey–Fuller regression show **no serial correlation** (Ljung–Box p > 0.28, except staples at p ≈ 0.04) but **strong ARCH effects** in chips, memory/equipment, power & DC and SPY (p < 0.001).
- Two consequences: lag 0 is adequate (lag 1 is reported as a check), and heteroskedasticity-robust wild-bootstrap critical values are the right primary choice.

## 2. Main result — index-level GSADF and date-stamping (RQ1)

Wild-bootstrap critical values. Episodes are date-stamped (BSADF above its 95% critical value for ≥ 5 consecutive months) **only for series whose full-sample GSADF is significant at 5%** (Phillips, Shi & Yu 2015: test first, then date).

| Layer | **Main: relative to S&P 500** GSADF (95% CV / 99% CV) | Episode (main) | Robustness: raw log prices GSADF (95% CV) | Episodes (raw) |
|---|---|---|---|---|
| Chips | 1.97 (3.06 / 3.97) | — | 1.69 (2.83) | — |
| **Memory, storage & equipment** | **4.18\*\*** (3.39 / 4.34) | **Jan 2026 – Jun 2026** | **3.28\*\*** (3.10) | Feb 2017 – Mar 2018, Feb 2021 – Dec 2021, Jan 2026 – Jun 2026 |
| Cloud | 0.51 (3.17 / 4.39) | — | 1.08 (2.73) | — |
| **Power & data centres** | **3.53\*\*** (2.96 / 4.00) | **Aug 2023 – Jan 2025** | 2.14 (2.89) | — |
| Software | 1.55 (2.78 / 3.90) | — | 1.38 (2.64) | — |
| Staples (control) | 0.31 (2.66 / 3.47) | — | 0.71 (2.51) | — |
| S&P 500 (SPY, raw only) | — | — | 1.43 (2.84) | — |

**ETF cross-check** (main setting, ETF / S&P 500): SMH 2.47 (CV 2.95), IGV 1.14 (3.06), SKYY 1.52 (3.12), XLP 0.74 (2.69). None is explosive, consistent with the hand-built chips, software, cloud and staples indices.

**Reading.**

- Relative to the market, **two of five AI layers are explosive at 5%: memory, storage & equipment and power & data centres.** Neither is significant at 1%. With six series tested at 5%, the chance of at least one false alarm is about 26% (1 − 0.95⁶), so the 1% result matters.
- **Memory is explosive in both models.** On raw prices it also shows 2017–18 and 2021 episodes: ordinary memory-chip cycles before ChatGPT. Measured against the market, only the 2026 episode remains.
- **Power is explosive only relative to the market.** On raw prices it is not significant.
- Chips, cloud, software, the staples control and the S&P 500 itself are not explosive.

![BSADF sequences, 95% wild-bootstrap critical values and date-stamped episodes (main setting).](../output/figures/02_bsadf_datestamping.png)

## 3. Robustness (RQ2)

### 3.1 Sensitivity grid: 16 settings per layer

2 definitions (log, level) × 2 critical values (wild bootstrap, Monte Carlo) × 2 windows (full; post-ChatGPT Dec 2022 – Oct 2026, T = 47) × 2 adjustments (raw, relative).

| Layer | Settings rejecting at 5% | Of which log + wild bootstrap (4 cells) | Pattern |
|---|---|---|---|
| **Memory, storage & equipment** | **16 / 16** | **4 / 4** | rejects under every definition, critical value, window and adjustment (post-ChatGPT relative: 3.91\*\*) |
| Power & data centres | 9 / 16 | 1 / 4 | log prices: full window only (main setting, plus both Monte Carlo cells); levels: all four full-window cells plus two post-window Monte Carlo cells; never in the post-ChatGPT window in log prices (relative: 1.48) |
| Chips | 5 / 16 | 0 / 4 | only with Monte Carlo critical values: the four level cells plus log · post · relative |
| Software | 2 / 16 | 0 / 4 | only levels + Monte Carlo, full window |
| Cloud | 1 / 16 | 0 / 4 | only levels + Monte Carlo, full window, raw |
| Staples (control) | 1 / 16 | 0 / 4 | levels + Monte Carlo, post window, raw → **false alarm** |

**What drives the verdict**, in order of influence:

1. **Critical values.** Monte Carlo critical values (2.07 for every series at T = 142) are much lower than the series-specific wild-bootstrap values (2.5–3.4). The simulation (section 6) shows Monte Carlo rejects a non-explosive random walk up to 28.5% of the time when volatility shifts, which is the case here (ARCH effects, section 1).
2. **Definition.** Price levels flag steady compounding growth: on raw price levels in the full window every AI layer has a GSADF above 3 (memory 12.3), versus 1.1–3.3 on raw log prices.
3. **Window and market adjustment** matter less, except for power, which needs both the full window and the market adjustment.

![GSADF statistic under the 16 robustness settings.](../output/figures/03_sensitivity_grid.png)

### 3.2 Lag 1 (main setting)

| Layer | Lag 0 | Lag 1 | 95% CV |
|---|---|---|---|
| Memory, storage & equipment | 4.18\*\* | 3.36\* | 3.39 |
| Power & data centres | 3.53\*\* | 3.00\*\* | 2.96 |
| Chips / cloud / software / staples | not explosive | not explosive | — |

With one lag, power stays significant at 5% and memory falls just below the 5% critical value (significant at 10%). Lag 0 is the specification the residual diagnostics support (no serial correlation, section 1), so we keep it as the main setting and report lag 1 as a sensitivity.

### 3.3 Weekly frequency (side check, Monte Carlo only)

Weekly indices (T = 618), main setting, Monte Carlo critical value 2.24: memory 4.03\*\*\*, power 3.35\*\*\*, chips 2.99\*\*\*, software 2.49\*\*, cloud 0.97, staples 0.93, SPY (raw) 1.45.
The wild bootstrap is computationally impractical at this T, so only Monte Carlo values are available. Weekly data confirm memory and power, but they also flag chips and software, which no monthly wild-bootstrap test does. Given how Monte Carlo values over-reject under changing volatility (section 6), we do not treat the weekly chips and software flags as evidence.

## 4. One stock or the whole segment? (lecturer feedback, point 2)

All tests in the main setting (stock price / S&P 500, wild bootstrap), each stock on its own sample with its own PSY window; stocks with fewer than 36 months are skipped.

**(a) Every constituent tested individually**

| Layer | Explosive at 5%, full sample | Explosive at 5%, post-ChatGPT | Expected by chance (5% of tested) |
|---|---|---|---|
| Chips | 0 / 8 | 0 / 8 | 0.4 |
| Memory, storage & equipment | **2 / 8 (WDC, STX)** | 2 / 8 (WDC, STX) | 0.4 |
| Cloud | 0 / 8 | 0 / 8 | 0.4 |
| Power & data centres | **1 / 8 (VST)** | 1 / 8 (VST) | 0.4 |
| Software | 0 / 9 | 0 / 9 | 0.45 |
| Staples | 0 / 8 | 0 / 8 | 0.4 |
| **All** | **3 / 49** | 3 / 49 | **2.45** |

Across all stocks, the number of explosive names is close to what chance alone produces. But the three hits are not scattered: they sit exactly in the two layers whose indices are explosive.

**(b) Leave-one-out and (c) dropping all individually explosive stocks at once**

| Layer | Index GSADF (95% CV) | Lowest leave-one-out GSADF | Without all individually explosive stocks | Verdict |
|---|---|---|---|---|
| **Memory, storage & equipment** | 4.18 (3.39) | 3.79 — survives dropping any single stock | without WDC and STX: 3.41 vs 3.44 → 10% only | **Segment-wide, storage-led** |
| **Power & data centres** | 3.53 (2.96) | 2.55 — loses 5% without VST or VRT | without VST: 2.55 vs 2.92 → not significant | **Concentrated in Vistra (VST) and Vertiv (VRT)** |
| Chips, cloud, software, staples | not explosive | — | — | none |

Verdict rule (`layer_verdict.csv`): *segment-wide* if the index stays explosive whichever single stock is dropped; *concentrated* if dropping one stock removes significance; *none* if the index is not explosive and stock hits are within chance.

**Interpretation.**

- **Memory is a layer-wide move with storage at the front.** Only the two storage makers are explosive on their own, yet the index survives the removal of any single stock, and even the six remaining memory-chip and equipment names are explosive at 10% without both of them. Averaging removes stock-specific noise, so the index shows the common explosive component more clearly than any single stock.
- **Power is a two-stock story.** The layer signal disappears without Vistra (power generation) or Vertiv (data-centre power and cooling equipment). The power layer also has no laggard stock. We call this result suggestive, not robust.
- Aggregation hides no exuberance elsewhere: no constituent of chips, cloud or software is explosive on its own.

![Individual stocks: GSADF relative to the 95% critical value.](../output/figures/04_single_stocks.png)

![Leave-one-out: layer GSADF without one stock at a time.](../output/figures/05_leave_one_out.png)

## 5. Bridge to the published Nvidia result

Basele, Phillips & Shi (2025) find speculative bubbles in the Nasdaq and the Magnificent Seven, including Nvidia. Their design differs from ours: monthly data; Nvidia's price relative to the Nasdaq (and a Fama–French-adjusted version); for the post-ChatGPT period Dec 2022 – Jan 2025 (26 observations; the paper also covers 2017–2021); full-sample GSADF without date-stamping. We do not replicate their design (lecturer point 3: priority to the main analysis). Instead we ask which setting is needed to flag Nvidia and eleven other large AI-related stocks over our sample (raw prices, full window):

| Setting | NVDA | Bridge stocks flagged at 5% (of 12) |
|---|---|---|
| Monthly · log · wild bootstrap | 1.86 (CV 2.43) — no | 0 (TSLA and MU at 10%) |
| Monthly · log · Monte Carlo | 1.86\* — 10% only | 2 (TSLA, MU) |
| Weekly · log · Monte Carlo | 1.61 — no | 2 (TSLA, MU; AMD at 10%) |
| Monthly · level · wild bootstrap | 6.92\*\* — yes | 4 (NVDA, AAPL, TSLA, PLTR) |
| Monthly · level · Monte Carlo | 6.92\*\*\* — yes | **12 / 12** |
| Weekly · level · Monte Carlo | 9.07\*\*\* — yes | **12 / 12** |

- Over 2015–2026, Nvidia is explosive **only on price levels**. On levels with Monte Carlo critical values, every bridge stock, Microsoft, Alphabet and Amazon included, is flagged. That setting cannot tell explosive behaviour apart from fast compounding growth.
- On log prices, which flag an accelerating *growth rate*, Nvidia's 2015–2026 path is not explosive at monthly or weekly frequency.
- This is not a contradiction of the published study: sample, benchmark and window differ. Our question is the layer, not the single stock.

## 6. Validation by simulation: size and power

200 simulated series per cell, PSY minimum window, 95% critical values (`simulation_size_power.csv`).

| Data-generating process | T | Rejection rate, Monte Carlo CV | Rejection rate, wild bootstrap CV | Bubble dated inside true episode |
|---|---|---|---|---|
| Random walk, constant volatility (size) | 142 / 47 | 7.5% / 3.0% | 2.5% / 2.0% | — |
| Random walk, GARCH(1,1) errors (size) | 142 / 47 | 7.5% / 7.5% | 2.0% / 1.0% | — |
| Random walk, volatility ×3 in 2nd half (size) | 142 / 47 | **28.5% / 21.5%** | 7.0% / 3.5% | — |
| PSY single bubble (power) | 142 / 47 | 77% / 82% | 65% / 44% | 75% / 62% |

**Implications.**

- **Monte Carlo critical values are unreliable** when volatility shifts: a non-explosive random walk is flagged up to 28.5% of the time. Our series have strong ARCH effects, so Monte Carlo rejections that the wild bootstrap does not confirm should be treated as likely false alarms.
- **The wild bootstrap holds size** (≤ 7%) but has limited power: at T = 47 it detects a simulated bubble less than half the time. A non-rejection in the post-ChatGPT window is therefore weak evidence of no explosive behaviour (relevant for power, section 3.1).
- Date-stamping placed the simulated bubble inside the true episode in 75% of runs at T = 142, so the pipeline works end to end.

## 7. Timing (RQ3)

Main setting, monthly, wild bootstrap:

1. **Power & data centres goes first: Aug 2023 – Jan 2025** (peak Nov 2024). Over this period the power index relative to the S&P 500 roughly doubled (from 179 to 346, Jan 2015 = 100).
2. **Memory, storage & equipment follows: Jan 2026 – Jun 2026** (peak Jun 2026). Relative to the market the index rose from 350 (Dec 2025) to 951 (Jun 2026); Micron rose about 3.4× between March and June 2026. By Oct 2026 the relative index had fallen back to 586, and the BSADF statistic fell below its critical value after June.
3. **Chips, cloud and software:** no explosive episode.

The sequence runs from physical infrastructure (power, then memory and storage) and not through compute or the platforms and applications where AI revenue is meant to accrue. This ordering is descriptive.

![Date-stamped explosive episodes by layer (main setting).](../output/figures/06_episode_timeline.png)

## 8. Answers to the research questions

- **RQ1 (Where).** Exuberance is neither a Nvidia story nor chain-wide. **Memory, storage & equipment** is explosive relative to the market, segment-wide and led by storage (WDC, STX). **Power & data centres** is also explosive relative to the market, but the result depends on two stocks (VST, VRT). Chips, cloud and software are not explosive.
- **RQ2 (Robustness).** Memory is explosive in 16 of 16 settings, on raw and market-adjusted prices, in the post-ChatGPT window, and after removing any single stock; with one lag it is significant at 10%. Power depends on the market adjustment, the full window and two stocks, but survives lag 1. Elsewhere, the verdict depends mainly on the critical values and on log versus level, and level-based tests with Monte Carlo values flag growth stocks and even the staples control once.
- **RQ3 (Timing).** Power & data centres (Aug 2023 – Jan 2025), then memory, storage & equipment (Jan – Jun 2026).
- **Expectations from the feasibility study.**
  - E1 (layers differ): confirmed.
  - E2 (staples not flagged): confirmed in the main setting; one false alarm in the level / Monte Carlo grid.
  - E3 (the definition and critical values matter): strongly confirmed.
  - E4 (a layer verdict may be driven by one or two stocks): confirmed for power (VST, VRT); not for memory, which is segment-wide.

## 9. Limitations

- **Survivorship and hindsight.** Yahoo data omit delisted firms, and the stock lists were chosen in 2026. Mitigations: laggards in four of five AI layers; leave-one-out; third-party ETF cross-check. The memory list is unchanged from our planning outline, fixed before any results; changes in other layers are recorded in `docs/decisions_log.md`. The power layer has no laggard, one more reason to treat that result as suggestive.
- **Multiple testing.** Six layer tests in the main setting, 96 grid cells and about 100 stock tests. We report 5% and 1% for the layers and compare stock hits with the number expected by chance; neither significant layer passes 1%.
- **Explosive is not a bubble.** GSADF detects explosive price paths. It cannot tell a speculative bubble from explosive expected earnings.
- **Power of the test.** At T = 47 the wild bootstrap detects a simulated bubble only 44% of the time (section 6), so non-rejections in the post-ChatGPT window are weak evidence.
- **Lag choice.** Memory is significant at 5% with lag 0 (supported by the residual diagnostics) and at 10% with lag 1.
- **Frequency.** Weekly results use Monte Carlo critical values only.
- **Simulation bootstrap.** The simulation uses a lean re-implementation of exuber's wild bootstrap for speed (matching its critical values up to bootstrap noise). All empirical results use exuber itself.
- **Date labels.** Monthly dates are shown as the first day of the month but refer to month-end prices.

## References

- Basele, R. B., Phillips, P. C. B. & Shi, S. (2025). Speculative Bubbles in the Recent AI Boom: Nasdaq and the Magnificent Seven. *Journal of Time Series Analysis*, 46(5), 814–828. (Working paper: Cowles Foundation Discussion Paper 2430.)
- Harvey, D. I., Leybourne, S. J., Sollis, R. & Taylor, A. M. R. (2016). Tests for Explosive Financial Bubbles in the Presence of Non-stationary Volatility. *Journal of Empirical Finance*, 38, 548–574.
- Phillips, P. C. B., Shi, S. & Yu, J. (2015). Testing for Multiple Bubbles. *International Economic Review*, 56(4), 1043–1078.
- Vasilopoulos, K., Pavlidis, E. & Martínez-García, E. (2022). exuber: Recursive Right-Tailed Unit Root Testing with R. *Journal of Statistical Software*, 103(10).