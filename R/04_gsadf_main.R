# =============================================================================
# 04_gsadf_main.R — MAIN ANALYSIS (priority per lecturer feedback)
# Index-level GSADF tests and BSADF date-stamping for the five AI layers and
# the staples control.
# Primary setting (fixed in the feasibility study, 20 Nov 2026, before results):
#   log(layer / S&P 500), full sample (Jan 2015–Oct 2026, T = 142), ADF lag 0,
#   wild-bootstrap critical values. Monte Carlo critical values reported alongside.
# Robustness: the same tests on raw log prices (not market-adjusted).
# Benchmark: S&P 500 (SPY), raw only (relative to itself it is a flat line).
# ETFs are run in the primary setting as a cross-check on the hand-built indices.
# Outputs: output/tables/gsadf_main.csv, episodes_main.csv, bsadf_main.csv,
#          gsadf_etf_check.csv  (columns `adjust` and `role` identify the setting)
# =============================================================================
source("R/00_config.R"); source("R/utils.R")
set.seed(SEED)

idx <- read_csv(P("data/processed/layer_indices_monthly.csv"), show_col_types = FALSE) |>
  filter(date >= START_DATE, date <= END_DATE)

runs <- bind_rows(
  tidyr::expand_grid(series = LAYERS, adjust = c("relative", "raw")),
  tibble(series = "SPY", adjust = "raw")) |>
  mutate(role = case_when(series == "SPY" ~ "benchmark",
                          adjust == PRIMARY_ADJUST ~ "primary",
                          TRUE ~ "robustness"))

t0 <- Sys.time()
main <- pmap(runs, \(series, adjust, role) {
  y   <- transform_series(idx[[series]], idx$SPY, "log", adjust)
  tag <- \(df) df |> mutate(adjust = adjust, role = role)
  wb  <- run_gsadf(y, idx$date, series, "wb")
  mc  <- run_gsadf(y, idx$date, series, "mc")
  list(summary  = bind_rows(tag(wb$summary), tag(mc$summary)),
       episodes = bind_rows(tag(wb$episodes) |> mutate(cv_type = "wb"),
                            tag(mc$episodes) |> mutate(cv_type = "mc")),
       bsadf    = bind_rows(tag(wb$bsadf) |> mutate(cv_type = "wb"),
                            tag(mc$bsadf) |> mutate(cv_type = "mc")))
})
message("Main GSADF runtime: ", round(difftime(Sys.time(), t0, units = "secs")), " s")

summ <- map(main, "summary")  |> list_rbind()
eps  <- map(main, "episodes") |> list_rbind()
bs   <- map(main, "bsadf")    |> list_rbind()
write_csv(summ, P("output/tables/gsadf_main.csv"))
write_csv(eps,  P("output/tables/episodes_main.csv"))
write_csv(bs,   P("output/tables/bsadf_main.csv"))
print(summ |> filter(cv_type == "wb") |>
        select(series, role, adjust, gsadf, cv95, cv99, stars, n_episodes, months_explosive), n = 50)
print(eps |> filter(cv_type == "wb") |> select(series, role, start, end, duration, peak_date), n = 50)

# ---- ETF cross-check (primary setting: ETF relative to SPY) -----------------
monthly <- read_csv(P("data/processed/monthly_prices.csv"), show_col_types = FALSE) |>
  filter(date >= START_DATE, date <= END_DATE)
spy_m <- monthly |> filter(ticker == "SPY") |> select(date, spy = price)
etfs  <- c(SMH = "chips + equipment", IGV = "software", SKYY = "cloud", XLP = "staples")
etf <- map(names(etfs), \(tk) {
  d <- monthly |> filter(ticker == tk) |> inner_join(spy_m, by = "date")
  y <- transform_series(d$price, d$spy, "log", PRIMARY_ADJUST)
  run_gsadf(y, d$date, tk, "wb")$summary |> mutate(compares_to = etfs[[tk]], adjust = PRIMARY_ADJUST)
}) |> list_rbind()
write_csv(etf, P("output/tables/gsadf_etf_check.csv"))
print(etf |> select(series, compares_to, adjust, T, gsadf, cv95, stars))