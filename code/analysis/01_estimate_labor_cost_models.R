# ============================================================
# Estimar los modelos de panel del coste laboral
# Author: José Luis Solá; código revisado por Daniel Sánchez Pazmiño
# Purpose: Estimar los modelos de efectos fijos y aleatorios del crecimiento
#   de los salarios y del coste laboral (Tabla 1 del artículo), con errores
#   estándar robustos agrupados por empresa, y la prueba de Hausman de cada
#   par de modelos.
# Inputs:  data/final/panel_coste_laboral.rds
# Outputs: outputs/tables/tabla_1_modelos_panel.md,
#   outputs/tables/tabla_1_modelos_panel.csv, outputs/tables/hausman.csv
# ============================================================

# 0. Setup ----

library(dplyr)
library(modelsummary)
library(plm)
library(purrr)
library(readr)
library(stringr)

etiquetas <- c(
  "crec_ventas_netas_w" = "Crecimiento de las ventas",
  "reforma" = "Reforma (2016 en adelante)",
  "reforma_crec_ventas_w" = "Reforma × crecimiento de las ventas",
  "activo_ventas_w" = "Activo / ventas",
  "sueldos_ventas_w" = "Sueldos / ventas (%)",
  "deuda_activo_w" = "Deuda comercial / activo (%)",
  "ppe_activo_w" = "Propiedad, planta y equipo / activo (%)",
  "roa_w" = "Rentabilidad del activo (%)",
  "ln_activo_w" = "Logaritmo del activo",
  "crecimiento_pib" = "Crecimiento del PIB (%)"
)

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

panel <- readRDS("data/final/panel_coste_laboral.rds") |>
  pdata.frame(index = c("ruc", "anio"))

# 2. Estimate models ----

# La misma especificación para los salarios y para el coste laboral total
# (salarios más aportes). Los efectos aleatorios usan el método de Wallace y
# Hussain, como en el artículo.

formula_sueldos <- crec_sueldos_w ~ crec_ventas_netas_w + reforma +
  reforma_crec_ventas_w + activo_ventas_w + sueldos_ventas_w +
  deuda_activo_w + ppe_activo_w + roa_w + ln_activo_w + crecimiento_pib

formula_coste <- update(formula_sueldos, crec_coste_laboral_w ~ .)

modelos <- list(
  "Salarios (EF)" = plm(formula_sueldos, data = panel, model = "within"),
  "Salarios (EA)" = plm(
    formula_sueldos,
    data = panel,
    model = "random",
    random.method = "walhus"
  ),
  "Coste laboral (EF)" = plm(formula_coste, data = panel, model = "within"),
  "Coste laboral (EA)" = plm(
    formula_coste,
    data = panel,
    model = "random",
    random.method = "walhus"
  )
)

# Hausman: la hipótesis nula es que los efectos aleatorios son consistentes

hausman <- tibble(
  variable = c("Salarios", "Coste laboral"),
  prueba = list(
    phtest(modelos[["Salarios (EF)"]], modelos[["Salarios (EA)"]]),
    phtest(modelos[["Coste laboral (EF)"]], modelos[["Coste laboral (EA)"]])
  )
) |>
  mutate(
    estadistico = map_dbl(prueba, "statistic"),
    grados_libertad = map_dbl(prueba, "parameter"),
    valor_p = map_dbl(prueba, "p.value")
  ) |>
  select(-prueba)

# 3. Write outputs ----

# Errores estándar HC0 de Arellano, que en plm agrupan por empresa

errores_robustos <- \(modelo) vcovHC(modelo, type = "HC0")

walk(
  str_c("outputs/tables/tabla_1_modelos_panel", c(".md", ".csv")),
  \(ruta) {
    modelsummary(
      modelos,
      output = ruta,
      vcov = errores_robustos,
      coef_map = etiquetas,
      stars = c("*" = 0.1, "**" = 0.05, "***" = 0.01),
      fmt = 3,
      gof_map = c("nobs", "r.squared")
    )
  }
)

write_csv(hausman, "outputs/tables/hausman.csv")
