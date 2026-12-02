# =============================================================================
# 06_single_stocks.R — LECTURER POINT 2: is exuberance concentrated in a few
# stocks or spread across a segment?  All tests in the primary setting:
# log(price / S&P 500), lag 0, wild-bootstrap critical values.
#  (a) GSADF on every constituent (plus the bridge names): full window (from the
#      stock's first full month) and post-ChatGPT window. PSY minimum window and
#      duration use each stock's own T. Stocks with T < 36 months are skipped.
#      Expected false alarms by chance = number tested x 5%.
#  (b) Leave-one-out: rebuild each layer index without one stock at a time and
#      re-run the primary GSADF test.
#  (c) One verdict per layer: segment-wide / concentrated / isolated stocks / none.
# Outputs: output/tables/gsadf_stocks.csv, episodes_stocks.csv,
#          stocks_layer_summary.csv, gsadf_leave_one_out.csv, layer_verdict.csv
# =============================================================================
source("R/00_config.R"); source("R/utils.R")
set.seed(SEED)

cons    <- read_csv(P("data/constituents.csv"), show_col_types = FALSE)
bench   <- read_csv(P("data/benchmarks.csv"), show_col_types = FALSE)
monthly <- read_csv(P("data/processed/monthly_prices.csv"), show_col_types = FALSE) |>
  filter(date <= END_DATE)
spy_m   <- monthly |> filter(ticker == "SPY") |> select(date, spy = price)
universe <- bind_rows(cons |> select(ticker, layer, role),
                      bench |> filter(type == "bridge") |> transmute(ticker, layer = "bridge", role = "bridge"))
BRIDGE_12 <- c("NVDA", "MSFT", "AAPL", "AMZN", "GOOGL", "META", "TSLA", "AVGO", "AMD", "ORCL", "PLTR", "MU")

# ---- (a) Individual stocks --------------------------------------------------
stock_run <- function(tk, window) {
  d <- monthly |> filter(ticker == tk, date >= START_DATE) |>
    inner_join(spy_m, by = "date") |> arrange(date)
  # IPO month is partial: start from the first full month
  first_ever <- min(monthly$date[monthly$ticker == tk])
  if (first_ever > as.Date("2014-12-01")) d <- d |> filter(date > first_ever)
  if (window == "post") d <- d |> filter(date >= POST_START)
  if (nrow(d) < 36) return(NULL)
  y <- transform_series(d$price, d$spy, "log", PRIMARY_ADJUST)
  r <- run_gsadf(y, d$date, tk, "wb")
  list(summary = r$summary |> mutate(window = window, start = min(d$date)),
       episodes = r$episodes |> mutate(window = window))
}
t0 <- Sys.time()
st <- expand_grid(ticker = universe$ticker, window = c("full", "post")) |>
  pmap(\(ticker, window) stock_run(ticker, window)) |> compact()
message("Single-stock runtime: ", round(difftime(Sys.time(), t0, units = "mins"), 1), " min")

stocks <- map(st, "summary") |> list_rbind() |> rename(ticker = series) |>
  left_join(universe, by = "ticker") |>
  mutate(bridge = ticker %in% BRIDGE_12, adjust = PRIMARY_ADJUST) |>
  select(layer, ticker, role, bridge, window, adjust, start, T, minw, min_dur, gsadf, cv95,
         reject_95, stars, n_episodes, months_explosive)
write_csv(stocks, P("output/tables/gsadf_stocks.csv"))
write_csv(map(st, "episodes") |> list_rbind() |> rename(ticker = series),
          P("output/tables/episodes_stocks.csv"))

# How many constituents are individually explosive, versus what chance alone gives?
layer_sum <- stocks |> filter(layer != "bridge") |> group_by(layer, window) |>
  summarise(n_tested = n(), n_explosive = sum(reject_95),
            expected_by_chance = n_tested * 0.05,
            explosive_names = paste(ticker[reject_95], collapse = " "), .groups = "drop") |>
  arrange(window, match(layer, LAYERS))
write_csv(layer_sum, P("output/tables/stocks_layer_summary.csv"))
print(layer_sum, width = 200)
stocks |> filter(layer != "bridge") |> group_by(window) |>
  summarise(n_tested = n(), n_explosive = sum(reject_95), expected_by_chance = n_tested * 0.05) |>
  print()

# ---- (b) Leave-one-out (primary setting) ------------------------------------
loo_all <- map(LAYERS, \(l) {
  tks <- cons$ticker[cons$layer == l]
  map(c("none", tks), \(drop) {
    ix <- build_ew_index(monthly, setdiff(tks, drop)) |> filter(date >= START_DATE) |>
      inner_join(spy_m, by = "date") |> arrange(date)
    y  <- transform_series(ix$index, ix$spy, "log", PRIMARY_ADJUST)
    run_gsadf(y, ix$date, l, "wb")$summary |> mutate(layer = l, dropped = drop)
  }) |> list_rbind()
}) |> list_rbind() |>
  mutate(adjust = PRIMARY_ADJUST) |>
  select(layer, dropped, adjust, cv_type, gsadf, cv95, reject_95, stars, months_explosive)
write_csv(loo_all, P("output/tables/gsadf_leave_one_out.csv"))

# ---- (c) One verdict per layer ----------------------------------------------
loo_sum <- loo_all |> group_by(layer) |>
  summarise(index_gsadf = gsadf[dropped == "none"], index_cv95 = cv95[dropped == "none"],
            index_explosive = reject_95[dropped == "none"],
            min_gsadf_loo = min(gsadf[dropped != "none"]),
            flipped_by = paste(dropped[dropped != "none" & reject_95 != reject_95[dropped == "none"]],
                               collapse = " "),
            .groups = "drop")

# Rule: also drop ALL individually explosive stocks of a layer at once (full window)
drop_expl <- layer_sum |> filter(window == "full", n_explosive > 0) |>
  pmap(\(layer, explosive_names, ...) {
    tks <- cons$ticker[cons$layer == layer]
    ix  <- build_ew_index(monthly, setdiff(tks, strsplit(explosive_names, " ")[[1]])) |>
      filter(date >= START_DATE) |> inner_join(spy_m, by = "date") |> arrange(date)
    run_gsadf(transform_series(ix$index, ix$spy, "log", PRIMARY_ADJUST), ix$date, layer, "wb")$summary |>
      transmute(layer = series, gsadf_wo_explosive = gsadf, cv95_wo_explosive = cv95,
                stars_wo_explosive = stars, reject_wo_explosive = reject_95)
  }) |> list_rbind()

verdict <- loo_sum |>
  left_join(layer_sum |> filter(window == "full") |>
              select(layer, n_tested, n_explosive, expected_by_chance, explosive_names), by = "layer") |>
  left_join(drop_expl, by = "layer") |>
  mutate(verdict = case_when(
    index_explosive & flipped_by == "" & (is.na(reject_wo_explosive) | reject_wo_explosive) ~
      "segment-wide: survives dropping any single stock and all individually explosive stocks",
    index_explosive & flipped_by == "" ~
      paste0("segment-wide but led by ", explosive_names, ": survives dropping any single stock; without all of them GSADF ",
             sprintf("%.2f", gsadf_wo_explosive), " vs 5% CV ", sprintf("%.2f", cv95_wo_explosive),
             " (", ifelse(stars_wo_explosive == "", "n.s.", stars_wo_explosive), ")"),
    index_explosive                    ~ paste("concentrated: loses 5% significance without", flipped_by),
    n_explosive > expected_by_chance   ~ "isolated stocks only: index not explosive",
    TRUE                               ~ "none: index not explosive, stock hits within chance")) |>
  arrange(match(layer, LAYERS))
write_csv(verdict, P("output/tables/layer_verdict.csv"))
print(verdict |> select(layer, index_gsadf, index_cv95, min_gsadf_loo, flipped_by, n_explosive,
                        explosive_names, gsadf_wo_explosive, cv95_wo_explosive, verdict), width = 250)