# Código

## Propósito

Todo el código que produce los resultados del artículo, en el orden en que
lo corre `MASTER.R`.

## Contenido

- `cleaning/00_download_supercias.R`: descarga y descomprime los estados
  financieros de SUPERCIAS 2011 a 2019.
- `cleaning/01_clean_supercias_panel.R`: construye el panel empresa-año y lo
  guarda en `data/final/masterdata.rds`.
- `analysis/01_estimate_labor_cost_models.R`: modelos de panel, diagnósticos
  y la tabla `outputs/tables/Tablas_EQ.txt`.
- `analysis/02_plot_labor_cost_growth.R`: los dos gráficos del artículo.
- `setup/style_project.R`: aplica `styler` y corre `lintr` (fuera del
  pipeline).

## Convención de nombres

`NN_verbo_descripcion.R`, con el número de orden de ejecución.

## Dependencias

Los scripts no instalan paquetes: usan `library()`.
