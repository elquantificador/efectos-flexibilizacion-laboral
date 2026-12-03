# ============================================================
# Graficar el crecimiento de salarios y coste laboral
# Author: José Luis Solá; código revisado por Daniel Sánchez Pazmiño
# Purpose: Sumar los salarios y el coste laboral (salarios más aportes) de
#   las empresas del panel por año, en dólares de 2019, y graficar su
#   crecimiento anual frente a la reforma laboral de 2016. Los gráficos
#   siguen el formato de los artículos de El Quantificador: sin título,
#   fuente ni logo dentro de la imagen, que van en el texto del artículo.
# Inputs:  data/final/panel_coste_laboral.rds
# Outputs: outputs/graphs/graf1-labor-market.png y .svg,
#   outputs/graphs/graf2-labor-market.png y .svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(purrr)
library(ragg)
library(scales)
library(stringr)
library(tibble)

anio_reforma <- 2016

color_linea <- "#006b8f"
color_reforma <- "#d54d54"

theme_articulo <- function() {
  theme_classic(base_size = 12) +
    theme(
      axis.text = element_text(colour = "grey20", size = 12),
      axis.title.x = element_text(size = 12, margin = margin(t = 8)),
      axis.title.y = element_text(size = 12, margin = margin(r = 8)),
      axis.line = element_line(colour = "grey60"),
      axis.ticks = element_line(colour = "grey60"),
      legend.position = "none",
      panel.grid = element_blank(),
      plot.margin = margin(8, 16, 8, 12)
    )
}

label_pct <- label_number(
  accuracy = 0.1,
  suffix = " %",
  decimal.mark = ",",
  style_negative = "minus"
)

graficos <- tribble(
  ~variable, ~eje_y, ~archivo,
  "sueldos", "Crecimiento anual de los salarios (%)", "graf1-labor-market",
  "coste_laboral", "Crecimiento anual del coste laboral (%)",
  "graf2-labor-market"
)

dir.create("outputs/graphs", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

panel <- readRDS("data/final/panel_coste_laboral.rds")

# 2. Calculate yearly growth ----

# Crecimiento del total de las empresas del panel de cada año, como
# diferencia de logaritmos. El panel cambia de empresas de un año a otro,
# así que la serie mezcla crecimiento y composición. El primer año del
# panel (2012) no tiene año previo y queda fuera.

crecimiento <- panel |>
  summarise(
    across(c(sueldos, coste_laboral), \(x) sum(x, na.rm = FALSE)),
    .by = anio
  ) |>
  arrange(anio) |>
  mutate(across(c(sueldos, coste_laboral), \(x) log(x / lag(x)) * 100)) |>
  filter(!is.na(sueldos))

# 3. Write outputs ----

# Cada año lleva su valor rotulado: encima del punto si el crecimiento es
# positivo y debajo si es negativo, sobre un fondo blanco para que la
# línea no lo tape. El año de la reforma va en rojo.

pwalk(graficos, \(variable, eje_y, archivo) {
  datos <- crecimiento |>
    mutate(
      valor = .data[[variable]],
      es_reforma = anio == anio_reforma,
      y_etiqueta = if_else(valor >= 0, valor + 1.4, valor - 1.4)
    )

  grafico <- ggplot(datos, aes(x = anio, y = valor)) +
    geom_hline(yintercept = 0, colour = "grey60", linewidth = 0.4) +
    geom_vline(
      xintercept = anio_reforma,
      colour = color_reforma,
      linetype = "dashed",
      linewidth = 0.6
    ) +
    annotate(
      "text",
      x = anio_reforma + 0.1,
      y = 12,
      label = "Reforma laboral\nde 2016",
      hjust = 0,
      vjust = 1,
      size = 4,
      colour = color_reforma,
      lineheight = 0.95
    ) +
    geom_line(colour = color_linea, linewidth = 1.1) +
    geom_point(aes(colour = es_reforma), size = 3.4) +
    geom_label(
      aes(y = y_etiqueta, label = label_pct(valor), colour = es_reforma),
      size = 4,
      fontface = "bold",
      fill = "white",
      label.size = 0,
      label.padding = unit(0.12, "lines")
    ) +
    scale_colour_manual(
      values = c("FALSE" = color_linea, "TRUE" = color_reforma)
    ) +
    scale_x_continuous(breaks = datos$anio, expand = expansion(add = 0.4)) +
    scale_y_continuous(
      limits = c(-8, 12),
      breaks = seq(-8, 12, by = 4),
      labels = label_number(decimal.mark = ",", style_negative = "minus")
    ) +
    labs(x = "Año", y = eje_y) +
    theme_articulo()

  ggsave(
    str_c("outputs/graphs/", archivo, ".png"),
    grafico,
    width = 8,
    height = 5.2,
    units = "in",
    dpi = 300,
    device = agg_png
  )
  ggsave(
    str_c("outputs/graphs/", archivo, ".svg"),
    grafico,
    width = 8,
    height = 5.2,
    units = "in",
    device = grDevices::svg
  )
})
