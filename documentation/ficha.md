# Ficha del artículo

Es el único lugar con datos propios del artículo; el README sigue la
plantilla común de los repositorios de El Quantificador.

## Identificación

- **Título:** Efecto de la flexibilización laboral en los costes salariales en Ecuador
- **Autoría:** José Luis Solá
- **Fecha de publicación:** 2025-08-19
- **Artículo publicado:** https://elquantificador.org/post/economia/2025-08-19-efecto-de-la-flexibilizacion-laboral-en-los-costes-salariales-en-ecuador/
- **Categoría:** Economía
- **Edición:** Julio - Diciembre 2025
- **Identificador del PDF (`doc_id`):** QNT-961E-1B22-3474

## Estado

Publicado el 2025-08-19. El texto publicado está en `article/index.md`, sus
dos figuras en `article/images/` y el PDF en
`pdf/articulos/2025-08-19-flexibilizacion.pdf`.

En diciembre de 2026 se reescribió el pipeline completo (ver Historial). Los
resultados nuevos no coinciden con la Tabla 1 publicada (ver Verificación).
Este cambio no toca el texto del artículo.

## Pregunta y alcance

El artículo pregunta si la reforma laboral de 2016 (Ley Orgánica para la
Protección del Trabajo Juvenil, Protección del Empleo y Seguro del Desempleo)
cambió el crecimiento de los salarios y del coste laboral total en las
empresas ecuatorianas. Usa un panel de empresas de 2011 a 2019, con estados
financieros de la Superintendencia de Compañías (SUPERCIAS), y estima modelos
de efectos fijos y aleatorios con una variable binaria para los años desde
2016 y el crecimiento de las ventas como control. La unidad de análisis es la
empresa por año, identificada por RUC.

## Requisitos

- R 4.5.2.
- Paquetes de R: dplyr, ggplot2, janitor, modelsummary, plm, purrr, ragg,
  readr, stringr, tibble, tidyr y WDI. Para revisar el estilo: lintr y
  styler.
- Unos 4 GB de memoria libre. La limpieza lee un archivo a la vez y solo las
  columnas que usa.
- Conexión a internet con acceso al portal de SUPERCIAS. Desde fuera de
  Ecuador el portal puede no responder.

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| Estados financieros de empresas (`estadosFinancieros_AAAA.zip`) | SUPERCIAS, portal de mercado de valores | 2011 a 2019 | Descarga automática desde `https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_AAAA.zip` | `code/cleaning/00_download_supercias.R` |
| Crecimiento del PIB real (NY.GDP.MKTP.KD.ZG) | Banco Mundial, WDI | 2011 a 2019 | Paquete `WDI` | `code/cleaning/00_download_macro.R` |
| Índice de precios al consumidor, 2010 = 100 (FP.CPI.TOTL) | Banco Mundial, WDI | 2011 a 2019 | Paquete `WDI` | `code/cleaning/00_download_macro.R` |

Cada zip de SUPERCIAS trae varios `balances_AAAA_N.txt` (52 en total) y sus
`catalogo_AAAA_N.txt`. Si el portal no responde, descarga los nueve zips a
mano desde una red con acceso, descomprímelos en `data/raw/` y corre `MASTER.R`
sin su primer script.

## Método

### Formatos contables

SUPERCIAS publicó los balances en siete formatos distintos entre 2011 y 2019:
el plan de cuentas de las NIIF (antiguo y nuevo) y varias versiones del
formulario 101 del SRI. El mismo número de cuenta puede significar cosas
distintas en dos formatos. Por eso la limpieza no elige columnas por posición:

1. `documentation/formatos_archivos.csv` asigna un formato a cada archivo,
   según qué cuentas tiene.
2. `documentation/cuentas_conceptos.csv` lista, para cada formato, las cuentas
   que suman cada concepto del modelo, con su descripción en el catálogo.
3. `01_clean_supercias_balances.R` pasa cada archivo a formato largo, lo une
   con esa tabla y suma por empresa y concepto.

Los doce conceptos son activo total, ventas netas, acreedores de largo y
corto plazo, propiedad, planta y equipo, resultado antes de impuestos, gastos
e ingresos financieros, y sueldos y aportes, cada uno separado entre costo de
producción y gasto. Para revisar o corregir qué cuentas entran en un
concepto, edita `cuentas_conceptos.csv`; el código no cambia.

### Panel y variables

`02_build_labor_cost_panel.R` pasa todos los montos a dólares de 2019 con el
IPC (deflactor = IPC de 2019 / IPC del año). El coste laboral es la suma de
sueldos y aportes a la seguridad social, de costo y de gasto.

El crecimiento es la diferencia de logaritmos frente al año anterior de la
misma empresa. Si a la empresa le falta el año anterior, el crecimiento queda
vacío y la observación sale del modelo. Los controles son activo sobre
ventas, sueldos sobre ventas, deuda comercial sobre activo, propiedad, planta
y equipo sobre activo, rentabilidad del activo (resultado de explotación sobre
activo), el logaritmo del activo y el crecimiento del PIB.

Filtros: activo no negativo; ventas, sueldos y aportes positivos; ventas que
no suben ni caen más de 50 % frente al año anterior; y variables del modelo
finitas. Después, cada variable se acota a sus percentiles 5 y 95.

### Estimación

`01_estimate_labor_cost_models.R` estima con `plm` efectos fijos (within) y
aleatorios (Wallace y Hussain) para el crecimiento de los salarios y del coste
laboral. Los errores estándar son HC0 de Arellano, agrupados por empresa.

## Salidas

- `data/intermediate/balances_conceptos.rds`: 687.921 filas empresa-año con
  los doce conceptos en dólares corrientes. No se versiona.
- `data/final/panel_coste_laboral.rds`: panel de 175.384 observaciones
  (2012 a 2019). No se versiona.
- `outputs/tables/tabla_1_modelos_panel.md` y `.csv`: los cuatro modelos.
- `outputs/tables/hausman.csv`: prueba de Hausman de cada par.
- `outputs/graphs/graf1-labor-market` y `graf2-labor-market`, en PNG y PDF:
  crecimiento agregado de los salarios y del coste laboral de las empresas del
  panel.
- `outputs/tables/session_info.txt`: registro de la corrida.

El pipeline no copia figuras a `article/images/`.

## Verificación

Corrida del 2026-12-02 con los 52 archivos de 2011 a 2019, en R 4.5.2.

| Variable | Publicado EF salarios | Nuevo EF salarios | Publicado EF coste | Nuevo EF coste |
|---|---|---|---|---|
| Crecimiento de las ventas | 0,421 | 0,342 | 0,412 | 0,340 |
| Reforma | -0,021 | -0,071 | -0,025 | -0,077 |
| Reforma × crecimiento de las ventas | -0,004 | -0,009 | -0,012 | -0,014 |
| Activo / ventas | -0,165 | -0,074 | -0,154 | -0,072 |
| Logaritmo del activo | 0,192 | 0,075 | 0,178 | 0,074 |
| Observaciones | 110.577 | 175.384 | 110.577 | 175.384 |
| R² | 0,262 | 0,193 | 0,262 | 0,195 |

Los signos se mantienen. La reforma sigue asociada a un crecimiento menor de
salarios y coste laboral, con un coeficiente unas tres veces mayor, y la
interacción con las ventas sigue cerca de cero (solo es significativa al
10 % en el modelo de efectos fijos del coste laboral). La elasticidad a las
ventas baja de 0,42 a 0,34. La prueba de Hausman rechaza los efectos
aleatorios en ambos casos (p < 0,001).

Las diferencias vienen de errores del pipeline anterior, corregidos aquí:

- el rezago se calculaba sobre un vector y no sobre el panel, así que no
  respetaba la empresa ni el año;
- los aportes no se deflactaban (error de nombre de columna) y los cocientes
  mezclaban numeradores corrientes con activos deflactados;
- el factor de 2019 era 1 en vez de usar el IPC de 2019 como base;
- las columnas se tomaban por posición, y en varios formatos esas posiciones
  no correspondían a las cuentas de sueldos, aportes o ventas;
- los sueldos y aportes registrados como costo de producción quedaban fuera
  en los formatos NIIF;
- en 2014 el panel anterior tenía unas 10.900 empresas frente a unas 30.000
  en los demás años.

## Material archivado

- `documentation/archive/report/texto-articulo.Rmd` y `refs.bib`: texto del
  artículo en R Markdown, sin código de análisis.

## Historial del repositorio

Antes de la plantilla, todo el análisis estaba en
`code/efectos_flexibilizacion_laboral_analisis.R`. En noviembre de 2026 se
dividió en cuatro scripts sin cambiar la lógica. En diciembre de 2026 se
reescribió el pipeline: la limpieza de 814 líneas
(`01_clean_supercias_panel.R`) se reemplazó por la lectura en formato largo
con las tablas de `documentation/` y el armado del panel; el PIB pasó de
datosmacro.expansion.com al Banco Mundial; el IPC dejó de estar escrito en el
script; la tabla pasó de `stargazer` a `modelsummary`; y los gráficos pasaron
de `dygraphs` y PhantomJS a `ggplot2`.

El [repositorio original](https://github.com/Joseluissola/Labor-market-analysis-in-Ecuador)
está en el perfil de GitHub del [autor](https://github.com/Joseluissola).
