# =============================================================================
# 10_paper_figures.R — compact figures for the final report (final_reports/*_paper.Rmd)
# Same data as 09_figures.R, but sized for an A4 page, smaller fonts and no
# titles (the captions live in the report).
# Outputs: output/figures/paper_fig1_relative.png, paper_fig2_bsadf.png,
#          paper_figA_grid.png
# =============================================================================
source("R/00_config.R")
theme_set(theme_minimal(base_size = 9) +
            theme(panel.grid.minor = element_blank(), legend.position = "bottom",
                  strip.text = element_text(face = "bold", size = 8)))
PAL <- c(chips = "#2a6f97", memory_equipment = "#c1121f", cloud = "#6a4c93",
         power_datacentre = "#e09f3e", software = "#2b9348", staples = "#7f7f7f", SPY = "#000000")
lab <- c(LAYER_LABELS, SPY = "S&P 500 (SPY)")
save_p <- function(p, f, w = 6.3, h = 3.2) ggsave(P("output/figures", f), p, width = w, height = h, dpi = 300, bg = "white")

idx <- read_csv(P("data/processed/layer_indices_monthly.csv"), show_col_types = FALSE) |>
  filter(date >= START_DATE, date <= END_DATE) |> arrange(date)

# Figure 1. Layer indices relative to the S&P 500 (what the main tests use)
rel <- idx |> pivot_longer(all_of(LAYERS), names_to = "series", values_to = "index") |>
  group_by(series) |> mutate(rel = 100 * (index / first(index)) / (SPY / first(SPY))) |> ungroup()
p1 <- ggplot(rel, aes(date, rel, colour = series)) +
  geom_hline(yintercept = 100, colour = "grey60") +
  geom_vline(xintercept = CHATGPT_DATE, linetype = 2, colour = "grey50") +
  annotate("text", x = CHATGPT_DATE, y = max(rel$rel), label = "ChatGPT launch", hjust = 1.05, size = 2.6, colour = "grey40") +
  geom_line(linewidth = 0.6) + scale_y_log10(labels = scales::comma) +
  scale_colour_manual(values = PAL, labels = lab, name = NULL) +
  guides(colour = guide_legend(nrow = 2)) +
  labs(x = NULL, y = "Relative to S&P 500 (log scale)")
save_p(p1, "paper_fig1_relative.png", h = 3.1)

# Figure 2. BSADF sequences vs wild-bootstrap 95% critical values, main setting
bs  <- read_csv(P("output/tables/bsadf_main.csv"), show_col_types = FALSE) |> filter(cv_type == "wb", role == "primary")
eps <- read_csv(P("output/tables/episodes_main.csv"), show_col_types = FALSE) |> filter(cv_type == "wb", role == "primary")
gs  <- read_csv(P("output/tables/gsadf_main.csv"), show_col_types = FALSE) |> filter(cv_type == "wb", role == "primary") |>
  mutate(stars = coalesce(stars, ""),
         strip = paste0(lab[series], ": GSADF ", sprintf("%.2f", gsadf), stars, " (CV ", sprintf("%.2f", cv95), ")"))
strip_lab <- setNames(gs$strip, gs$series)
p2 <- ggplot(bs |> mutate(series = factor(series, LAYERS))) +
  geom_rect(data = eps |> mutate(series = factor(series, LAYERS)),
            aes(xmin = start, xmax = end + 27, ymin = -Inf, ymax = Inf), fill = "#c1121f", alpha = 0.15) +
  geom_line(aes(date, bsadf), linewidth = 0.45) +
  geom_line(aes(date, cv95), colour = "#c1121f", linetype = 2, linewidth = 0.45) +
  facet_wrap(~series, ncol = 2, labeller = as_labeller(strip_lab)) +
  labs(x = NULL, y = "BSADF")
save_p(p2, "paper_fig2_bsadf.png", h = 4.4)

# Appendix figure. Sensitivity grid (16 settings x 6 layers)
grid <- read_csv(P("output/tables/gsadf_grid.csv"), show_col_types = FALSE) |>
  mutate(stars = coalesce(stars, ""),
         setting = paste(definition, toupper(cv_type), window, adjust, sep = " | "),
         ratio = gsadf / cv95,
         layer = factor(lab[layer], lab[LAYERS]))
p3 <- ggplot(grid, aes(layer, setting, fill = ratio)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = paste0(sprintf("%.2f", gsadf), stars)), size = 2.4) +
  scale_fill_gradient2(low = "#2a6f97", mid = "white", high = "#c1121f", midpoint = 1,
                       name = "GSADF / 95% CV") +
  labs(x = NULL, y = NULL) + theme(axis.text.x = element_text(angle = 20, hjust = 1))
save_p(p3, "paper_figA_grid.png", h = 4.6)
message("Paper figures written to output/figures/")
