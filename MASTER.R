# ============================================================
# Reproducir el artículo
# Author: José Luis Solá; código revisado por Daniel Sánchez Pazmiño
# Purpose: Ejecutar en orden los scripts de descarga, limpieza y análisis
#   del efecto de la reforma laboral de 2016 en los costes salariales,
#   desde la raíz del repositorio. Ver el artículo es un paso aparte,
#   documentado en README.md.
# Inputs:  Los scripts de code/cleaning y code/analysis
# Outputs: data/raw, data/intermediate/balances_conceptos.rds,
#   data/final/panel_coste_laboral.rds, outputs/tables y outputs/graphs
# ============================================================

# 0. Setup ----

library(purrr)

pipeline_scripts <- c(
  "code/cleaning/00_download_supercias.R",
  "code/cleaning/00_download_macro.R",
  "code/cleaning/01_clean_supercias_balances.R",
  "code/cleaning/02_build_labor_cost_panel.R",
  "code/analysis/01_estimate_labor_cost_models.R",
  "code/analysis/02_plot_labor_cost_growth.R",
  "code/analysis/03_export_observable_json.R"
)

# 1. Run the pipeline ----

# Cada script corre en su propio entorno para que los objetos no pasen de
# un paso a otro; un error en cualquier script detiene la corrida.

walk(
  pipeline_scripts,
  \(pipeline_script) {
    source(pipeline_script, local = new.env(), encoding = "UTF-8")
  }
)

# 2. Write run record ----

writeLines(
  capture.output(sessionInfo()),
  "outputs/tables/session_info.txt"
)

message("Pipeline completo. Revisa outputs/.")
