# Código

## Propósito

Todo el código que produce los resultados del artículo, en el orden en que
lo corre `MASTER.R`.

## Contenido

- `cleaning/00_download_supercias.R`: descarga y descomprime los estados
  financieros de SUPERCIAS 2011 a 2019 en `data/raw/`.
- `cleaning/00_download_macro.R`: descarga del Banco Mundial (WDI) el
  crecimiento del PIB y el IPC de Ecuador en `data/raw/wdi_ecuador.rds`.
- `cleaning/01_clean_supercias_balances.R`: lee los 52 archivos de balances
  y suma, por empresa y año, las cuentas de cada concepto contable según el
  formato del archivo. Escribe `data/intermediate/balances_conceptos.rds`.
- `cleaning/02_build_labor_cost_panel.R`: deflacta, calcula crecimientos y
  cocientes, filtra y winsoriza. Escribe `data/final/panel_coste_laboral.rds`.
- `analysis/01_estimate_labor_cost_models.R`: los cuatro modelos de panel,
  la prueba de Hausman y la Tabla 1 en `outputs/tables/`.
- `analysis/02_plot_labor_cost_growth.R`: los dos gráficos del artículo.
- `analysis/03_export_observable_json.R`: los datos de los dos gráficos
  interactivos del sitio en `outputs/observable/`.
- `setup/style_project.R`: aplica `styler` y corre `lintr` (fuera del
  pipeline).

## Convención de nombres

`NN_verbo_descripcion.R`, con el número de orden de ejecución.

## Dependencias

Los scripts no instalan paquetes: usan `library()`. La limpieza lee dos
tablas de `documentation/`: `formatos_archivos.csv` y
`cuentas_conceptos.csv`.
