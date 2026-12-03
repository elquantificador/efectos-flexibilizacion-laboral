# ============================================================
# Graficar el crecimiento de salarios y coste laboral
# Author: José Luis Solá; código revisado por Daniel Sánchez Pazmiño
# Purpose: Sumar los salarios y el coste laboral (salarios más aportes) de
#   las empresas del panel por año, en dólares de 2019, y graficar su
#   crecimiento anual frente a la reforma laboral de 2016.
# Inputs:  data/final/panel_coste_laboral.rds
# Outputs: outputs/graphs/graf1-labor-market.png y .pdf,
#   outputs/graphs/graf2-labor-market.png y .pdf
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(purrr)
library(ragg)
library(stringr)
library(tibble)

anio_reforma <- 2016

theme_project <- function(base_size = 14) {
  theme_minimal(base_size = base_size) +
    theme(
      text = element_text(family = "serif"),
      axis.line.x = element_line(colour = "black"),
      plot.background = element_rect(fill = "white", colour = "white"),
      panel.border = element_rect(colour = "black", fill = NA, linewidth = 1),
      panel.grid.major = element_line(linetype = "dashed"),
      panel.grid.minor = element_blank(),
      plot.caption = element_text(hjust = 0),
      legend.position = "bottom"
    )
}

graficos <- tribble(
  ~variable, ~titulo, ~archivo,
  "sueldos", "Crecimiento de los salarios", "graf1-labor-market",
  "coste_laboral", "Crecimiento del coste laboral total", "graf2-labor-market"
)

nota <- str_wrap(
  str_c(
    "Fuente: Superintendencia de Compañías. Suma de las empresas del panel, ",
    "en dólares de 2019. La línea punteada marca la reforma de 2016."
  ),
  width = 100
)

dir.create("outputs/graphs", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

panel <- readRDS("data/final/panel_coste_laboral.rds")

# 2. Calculate yearly growth ----

# Crecimiento del total de las empresas del panel de cada año, como
# diferencia de logaritmos. El panel cambia de empresas de un año a otro,
# así que la serie mezcla crecimiento y composición.

crecimiento <- panel |>
  summarise(across(c(sueldos, coste_laboral), sum), .by = anio) |>
  arrange(anio) |>
  mutate(across(c(sueldos, coste_laboral), \(x) log(x / lag(x)) * 100)) |>
  filter(!is.na(sueldos))

# 3. Write outputs ----

pwalk(graficos, \(variable, titulo, archivo) {
  grafico <- ggplot(crecimiento, aes(x = anio, y = .data[[variable]])) +
    geom_hline(yintercept = 0, colour = "grey40") +
    geom_vline(xintercept = anio_reforma, linetype = "dashed") +
    geom_line(colour = "#0D3692", linewidth = 1) +
    geom_point(colour = "#0D3692", size = 2.5) +
    scale_x_continuous(breaks = crecimiento$anio) +
    labs(
      title = titulo,
      x = "Año",
      y = "Crecimiento anual (%)",
      caption = nota
    ) +
    theme_project(base_size = 12)

  ggsave(
    str_c("outputs/graphs/", archivo, ".png"),
    grafico,
    width = 20,
    height = 12,
    units = "cm",
    dpi = 300,
    device = agg_png
  )
  ggsave(
    str_c("outputs/graphs/", archivo, ".pdf"),
    grafico,
    width = 20,
    height = 12,
    units = "cm"
  )
})
