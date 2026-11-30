# ============================================================
# Reproducir el artículo
# Author: José Luis Solá
# Purpose: Ejecutar en orden los scripts de descarga, limpieza y análisis
#   del efecto de la reforma laboral de 2016 en los costes salariales,
#   desde la raíz del repositorio. Ver el artículo es un paso aparte,
#   documentado en README.md.
# Inputs:  Los scripts de code/cleaning y code/analysis
# Outputs: data/raw, data/final/masterdata.rds, outputs/tables/Tablas_EQ.txt
#   y outputs/graphs/graf1-labor-market.png y graf2-labor-market.png
# ============================================================

# 0. Setup ----

library(purrr)

pipeline_scripts <- c(
  "code/cleaning/00_download_supercias.R",
  "code/cleaning/01_clean_supercias_panel.R",
  "code/analysis/01_estimate_labor_cost_models.R",
  "code/analysis/02_plot_labor_cost_growth.R"
)

# 1. Run the pipeline ----

# Cada script corre en su propio entorno para que los objetos no pasen de
# un paso a otro; un stop() en cualquier script detiene la corrida.

walk(
  pipeline_scripts,
  \(pipeline_script) {
    source(pipeline_script, local = new.env(), encoding = "UTF-8")
  }
)

# 2. Write run record ----

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

writeLines(
  capture.output(sessionInfo()),
  "outputs/tables/session_info.txt"
)

message("Pipeline completo. Revisa outputs/.")
