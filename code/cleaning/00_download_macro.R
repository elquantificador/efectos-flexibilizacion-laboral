# ============================================================
# Descargar el PIB y el IPC de Ecuador
# Author: José Luis Solá; código revisado por Daniel Sánchez Pazmiño
# Purpose: Descargar de los Indicadores del Desarrollo Mundial del Banco
#   Mundial el crecimiento anual del PIB real (NY.GDP.MKTP.KD.ZG) y el índice
#   de precios al consumidor (FP.CPI.TOTL, 2010 = 100) de Ecuador, 2011 a
#   2019. El Banco Mundial publica las series del BCE y del INEC.
# Inputs:  API de WDI (paquete WDI)
# Outputs: data/raw/wdi_ecuador.rds
# ============================================================

# 0. Setup ----

library(dplyr)
library(WDI)

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

# 1. Download ----

wdi_ecuador <- WDI(
  country = "EC",
  indicator = c(
    crecimiento_pib = "NY.GDP.MKTP.KD.ZG",
    ipc = "FP.CPI.TOTL"
  ),
  start = 2011,
  end = 2019
) |>
  select(anio = year, crecimiento_pib, ipc) |>
  arrange(anio)

# 2. Write outputs ----

saveRDS(wdi_ecuador, "data/raw/wdi_ecuador.rds")
