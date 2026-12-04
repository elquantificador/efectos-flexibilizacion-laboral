# ============================================================
# Exportar los datos de los gráficos interactivos
# Author: Daniel Sánchez Pazmiño
# Purpose: Escribir un JSON por gráfico del artículo para la versión
#   interactiva (Observable Plot) en elquantificador.org. Repite el
#   cálculo de code/analysis/02_plot_labor_cost_growth.R: crecimiento
#   anual del total de salarios y de coste laboral de las empresas del
#   panel, en dólares de 2019, con los mismos colores y la marca de la
#   reforma de 2016.
# Inputs:  data/final/panel_coste_laboral.rds
# Outputs: outputs/observable/grafico1.json, outputs/observable/grafico2.json
# ============================================================

# 0. Setup ----

library(dplyr)
library(jsonlite)
library(purrr)
library(scales)
library(tibble)

output_dir <- "outputs/observable"
script_path <- "code/analysis/03_export_observable_json.R"
chart_prefix <- "flexibilizacion-2025"
anio_reforma <- 2016

color_linea <- "#006b8f"
color_reforma <- "#d54d54"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# La misma etiqueta de los PNG: un decimal, coma decimal y signo menos.

label_pct <- label_number(
  accuracy = 0.1,
  suffix = " %",
  decimal.mark = ",",
  style_negative = "minus"
)

graficos <- tribble(
  ~variable, ~serie, ~eje_y, ~nombre,
  "sueldos", "Salarios", "Crecimiento anual de los salarios (%)", "grafico1",
  "coste_laboral", "Coste laboral", "Crecimiento anual del coste laboral (%)",
  "grafico2"
)

# 1. Read inputs ----

panel <- readRDS("data/final/panel_coste_laboral.rds")

# 2. Calculate yearly growth ----

# Diferencia de logaritmos del total del panel de cada año, como en el
# gráfico de R; 2012 no tiene año previo y queda fuera.

crecimiento <- panel |>
  summarise(
    across(c(sueldos, coste_laboral), \(x) sum(x, na.rm = FALSE)),
    .by = anio
  ) |>
  arrange(anio) |>
  mutate(across(c(sueldos, coste_laboral), \(x) log(x / lag(x)) * 100)) |>
  filter(!is.na(sueldos))

# 3. Build chart payloads ----

charts <- pmap(graficos, \(variable, serie, eje_y, nombre) {
  list(
    id = paste0(chart_prefix, "-", nombre),
    kind = "line",
    config = list(
      x = "anio",
      y = "crecimiento",
      series = "serie",
      x_format = "year",
      x_label = "Año",
      y_label = eje_y,
      y_domain = c(-8, 12),
      y_ticks = seq(-8, 12, by = 4),
      value_format = "percent_points",
      zero_rule = TRUE,
      point_label = "etiqueta",
      point_label_color = color_linea,
      highlight_x = anio_reforma,
      highlight_color = color_reforma,
      reference_x = anio_reforma,
      reference_color = color_reforma,
      reference_label = "Reforma laboral\nde 2016",
      palette = set_names(list(color_linea), serie)
    ),
    source_script = script_path,
    data = crecimiento |>
      transmute(
        anio,
        serie = serie,
        crecimiento = round(.data[[variable]], 3),
        etiqueta = label_pct(.data[[variable]])
      )
  )
}) |>
  set_names(graficos$nombre)

# 4. Write outputs ----

iwalk(
  charts,
  \(chart, name) write_json(
    chart,
    file.path(output_dir, paste0(name, ".json")),
    auto_unbox = TRUE,
    digits = NA,
    pretty = TRUE,
    dataframe = "rows"
  )
)

message("JSON de los gráficos interactivos escritos en ", output_dir)
