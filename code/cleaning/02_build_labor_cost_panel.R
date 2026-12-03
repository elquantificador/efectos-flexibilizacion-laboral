# ============================================================
# Armar el panel de coste laboral
# Author: José Luis Solá; código revisado por Daniel Sánchez Pazmiño
# Purpose: Pasar los conceptos contables a precios de 2019, construir las
#   tasas de crecimiento y los cocientes del modelo, aplicar los filtros del
#   artículo y winsorizar al 5 %. La unidad es la empresa (RUC) por año.
# Inputs:  data/intermediate/balances_conceptos.rds, data/raw/wdi_ecuador.rds
# Outputs: data/final/panel_coste_laboral.rds
# ============================================================

# 0. Setup ----

library(dplyr)

anio_reforma <- 2016
anio_precios <- 2019
percentiles_winsor <- c(0.05, 0.95)

conceptos <- c(
  "activo_total", "ventas_netas", "acreedores_lp", "acreedores_cp",
  "propiedad_planta_equipo", "resultado_antes_impuestos",
  "gastos_financieros", "ingresos_financieros",
  "sueldos_costo", "sueldos_gasto", "aportes_costo", "aportes_gasto"
)

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

balances <- readRDS("data/intermediate/balances_conceptos.rds")

macro <- readRDS("data/raw/wdi_ecuador.rds") |>
  mutate(deflactor = ipc[anio == anio_precios] / ipc)

# 2. Prepare data ----

# Un concepto sin cuentas en el formato del archivo (los aportes del costo en
# el plan de cuentas) vale 0, como en la suma original. Todos los montos
# pasan a dólares de 2019 con el IPC.

panel <- balances |>
  left_join(macro, by = join_by(anio)) |>
  mutate(
    across(all_of(conceptos), \(x) coalesce(x, 0) * deflactor),
    sueldos = sueldos_costo + sueldos_gasto,
    aportes = aportes_costo + aportes_gasto,
    coste_laboral = sueldos + aportes
  )

# Cocientes en porcentaje del activo o de las ventas. El resultado de
# explotación es el resultado antes de impuestos sin la parte financiera y
# no operacional.

panel <- panel |>
  mutate(
    activo_ventas = activo_total / ventas_netas,
    sueldos_ventas = sueldos / ventas_netas * 100,
    deuda_activo = (acreedores_lp + acreedores_cp) / activo_total * 100,
    ppe_activo = propiedad_planta_equipo / activo_total * 100,
    resultado_explotacion = resultado_antes_impuestos + gastos_financieros -
      ingresos_financieros,
    roa = resultado_explotacion / activo_total * 100,
    ln_activo = log(activo_total)
  )

# El crecimiento es la diferencia de logaritmos con el año anterior de la
# misma empresa. Si a la empresa le falta el año anterior, queda en NA.

panel <- panel |>
  arrange(ruc, anio) |>
  mutate(
    anio_consecutivo = lag(anio) == anio - 1,
    ventas_relativas = if_else(
      anio_consecutivo,
      ventas_netas / lag(ventas_netas),
      NA
    ),
    across(
      c(sueldos, aportes, coste_laboral, ventas_netas),
      \(x) if_else(anio_consecutivo, log(x / lag(x)), NA),
      .names = "crec_{.col}"
    ),
    .by = ruc
  ) |>
  mutate(
    reforma = as.integer(anio >= anio_reforma),
    reforma_crec_ventas = reforma * crec_ventas_netas
  )

# 3. Apply sample filters ----

# Filtros del artículo: activo no negativo, ventas y costes laborales
# positivos, ventas que no suben más de 50 % ni caen más de 50 % frente al año
# anterior, y variables del modelo finitas.

variables_modelo <- c(
  "crec_sueldos", "crec_coste_laboral", "crec_aportes", "crec_ventas_netas",
  "reforma_crec_ventas", "activo_ventas", "sueldos_ventas", "deuda_activo",
  "ppe_activo", "roa", "ln_activo"
)

panel <- panel |>
  filter(
    activo_total >= 0,
    ventas_netas > 0,
    sueldos > 0,
    aportes > 0,
    is.na(ventas_relativas) | between(ventas_relativas, 0.5, 1.5),
    if_all(all_of(variables_modelo), is.finite)
  )

# Cada variable del modelo se acota a sus percentiles 5 y 95 en la muestra
# final. La interacción se winsoriza por su cuenta, como en el artículo.

panel <- panel |>
  mutate(across(
    all_of(variables_modelo),
    \(x) {
      limites <- quantile(x, percentiles_winsor)
      pmin(pmax(x, limites[1]), limites[2])
    },
    .names = "{.col}_w"
  ))

# 4. Write outputs ----

panel_coste_laboral <- panel |>
  select(
    ruc, anio, expediente, nombre, rama_actividad, ciiu, formato,
    sueldos, aportes, coste_laboral, ventas_netas, activo_total,
    crecimiento_pib, reforma, ends_with("_w")
  )

saveRDS(panel_coste_laboral, "data/final/panel_coste_laboral.rds")
