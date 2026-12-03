# ============================================================
# Descargar los estados financieros de SUPERCIAS
# Author: José Luis Solá; código revisado por Daniel Sánchez Pazmiño
# Purpose: Descargar y descomprimir los estados financieros de las empresas
#   (2011 a 2019) del portal de mercado de valores de la Superintendencia
#   de Compañías. Cada zip trae los archivos balances_AAAA_N.txt y
#   catalogo_AAAA_N.txt de ese año.
# Inputs:  https://mercadodevalores.supercias.gob.ec/reportes/zip/
# Outputs: data/raw/balances_AAAA_N.txt y data/raw/catalogo_AAAA_N.txt
# ============================================================

# 0. Setup ----

library(purrr)
library(stringr)

anios <- 2011:2019
url_base <- "https://mercadodevalores.supercias.gob.ec/reportes/zip"

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

# Cada zip pesa decenas de megas; el plazo de 60 segundos de R lo corta

options(timeout = 600)

# 1. Download ----

walk(anios, \(anio) {
  zip_anio <- str_glue("data/raw/estadosFinancieros_{anio}.zip")

  download.file(
    str_glue("{url_base}/estadosFinancieros_{anio}.zip"),
    zip_anio,
    mode = "wb"
  )
  unzip(zip_anio, exdir = "data/raw")
  file.remove(zip_anio)
})
