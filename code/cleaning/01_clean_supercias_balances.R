# ============================================================
# Limpiar los balances de SUPERCIAS
# Author: José Luis Solá; código revisado por Daniel Sánchez Pazmiño
# Purpose: Leer los 52 archivos de balances (2011 a 2019) y sumar, para cada
#   empresa, las cuentas de cada concepto contable del modelo según el
#   formato del archivo. Los formatos y sus cuentas están en
#   documentation/formatos_archivos.csv y documentation/cuentas_conceptos.csv.
# Inputs:  data/raw/balances_AAAA_N.txt, documentation/formatos_archivos.csv,
#   documentation/cuentas_conceptos.csv
# Outputs: data/intermediate/balances_conceptos.rds
# ============================================================

# 0. Setup ----

library(dplyr)
library(janitor)
library(purrr)
library(readr)
library(stringr)
library(tidyr)

columnas_id <- c("EXPEDIENTE", "RUC", "NOMBRE", "RAMA_ACTIVIDAD", "CIIU")

dir.create("data/intermediate", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

formatos <- read_csv(
  "documentation/formatos_archivos.csv",
  col_types = cols(anio = col_integer(), .default = col_character())
)

cuentas <- read_csv(
  "documentation/cuentas_conceptos.csv",
  col_types = cols(.default = col_character())
)

# 2. Sum accounts by concept ----

# Cada archivo se lee con solo la identificación y las cuentas de su formato.
# Los montos vienen con coma decimal y se leen como texto para convertirlos
# sin depender de la configuración regional. Una cuenta vacía no suma; una
# empresa sin ninguna cuenta del concepto queda con 0, como en el original.

balances <- formatos |>
  select(archivo, anio, formato) |>
  pmap(\(archivo, anio, formato) {
    cuentas_formato <- cuentas |>
      filter(formato == .env$formato)

    columnas_formato <- c(columnas_id, str_c("CUENTA_", cuentas_formato$cuenta))

    read_tsv(
      file.path("data/raw", archivo),
      col_select = any_of(columnas_formato),
      col_types = cols(.default = col_character()),
      locale = locale(encoding = "latin1"),
      quote = "",
      name_repair = "unique_quiet",
      progress = FALSE
    ) |>
      clean_names() |>
      filter(!is.na(ruc)) |>
      pivot_longer(
        starts_with("cuenta_"),
        names_to = "cuenta",
        names_prefix = "cuenta_",
        values_to = "valor"
      ) |>
      mutate(valor = as.numeric(str_replace(valor, ",", "."))) |>
      inner_join(
        cuentas_formato |> select(cuenta, concepto),
        by = join_by(cuenta),
        relationship = "many-to-many"
      ) |>
      summarise(
        valor = sum(valor, na.rm = TRUE),
        .by = c(expediente, ruc, nombre, rama_actividad, ciiu, concepto)
      ) |>
      pivot_wider(names_from = concepto, values_from = valor) |>
      mutate(anio = anio, archivo = archivo, formato = formato, .before = 1)
  }) |>
  list_rbind()

# 3. Write outputs ----

saveRDS(balances, "data/intermediate/balances_conceptos.rds")
