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

El repositorio se adaptó a la plantilla en noviembre de 2026. El script único
del autor se dividió en cuatro scripts que `MASTER.R` corre en orden. La
corrida de verificación no pasó de la descarga: el portal de SUPERCIAS no
respondió desde la red donde se hizo la adaptación (ver Verificación).

## Pregunta y alcance

El artículo pregunta si la reforma laboral de 2016 (Ley Orgánica para la
Protección del Trabajo Juvenil, Protección del Empleo y Seguro del Desempleo)
cambió el crecimiento de los salarios y del coste laboral total en las
empresas ecuatorianas. Usa un panel de empresas de 2011 a 2019, con estados
financieros de la Superintendencia de Compañías (SUPERCIAS), y estima modelos
de efectos fijos y aleatorios con una variable binaria para los años desde 2016
y el crecimiento de las ventas como control. La unidad de análisis es la
empresa por año, identificada por RUC.

## Requisitos

- R 4.5.2 (la corrida de adaptación; el README anterior recomendaba 4.0 o
  superior).
- Paquetes de R: DescTools, dplyr, dygraphs, foreign, GGally, ggplot2, Hmisc,
  htmlwidgets, lattice, lmtest, lubridate, outliers, plm, plotly, plyr, purrr,
  reshape2, rvest, sandwich, stargazer, tidyverse, tseries, webshot. Para
  revisar el estilo: lintr y styler.
- PhantomJS para exportar los gráficos a PNG con `webshot`. Instálalo una vez,
  fuera del pipeline, con `webshot::install_phantomjs()`. El script original
  lo instalaba en cada corrida; en la adaptación esa línea se quitó.
- Conexión a internet con acceso al portal de SUPERCIAS. Desde fuera de
  Ecuador el portal puede no responder.

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| Estados financieros de empresas (`estadosFinancieros_AAAA.zip`) | Superintendencia de Compañías, Valores y Seguros (SUPERCIAS), portal de mercado de valores | 2011 a 2019 | Descarga automática desde `https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_AAAA.zip` | `code/cleaning/00_download_supercias.R` |
| Crecimiento del PIB de Ecuador | datosmacro.expansion.com | 2011 a 2019 | Lectura automática de la tabla de `https://datosmacro.expansion.com/pib/ecuador` | `code/cleaning/01_clean_supercias_panel.R` |
| Inflación (IPC) de Ecuador | Banco Mundial, serie FP.CPI.TOTL.ZG | 2011 a 2019 | Tasas escritas en el script | `code/cleaning/01_clean_supercias_panel.R` |

Los datos no están en el repositorio: `00_download_supercias.R` descarga y
descomprime los nueve `.zip` en `data/raw/`, que git ignora. Si el portal no
responde, descarga los nueve archivos a mano desde una red con acceso, ponlos
en `data/raw/` y descomprímelos allí; luego corre desde
`code/cleaning/01_clean_supercias_panel.R` en adelante (el script de descarga
los vuelve a descargar siempre).

Dos insumos pueden haber cambiado desde la corrida original del autor.
SUPERCIAS puede haber vuelto a publicar los archivos, lo que importa porque
`01_clean_supercias_panel.R` toma columnas por posición
(`select(1:7,558:578)`). Y datosmacro publica la serie del PIB vigente, que
puede incluir revisiones. En noviembre de 2026 la
tabla de datosmacro seguía teniendo el formato que espera el script (año y
crecimiento en la cuarta columna).

## Salidas

- `data/final/masterdata.rds`: panel empresa-año limpio y winsorizado, que
  leen los dos scripts de análisis. No se versiona.
- `outputs/tables/Tablas_EQ.txt`: tabla `stargazer` en texto con los cuatro
  modelos de panel (efectos fijos y aleatorios para salarios y coste
  laboral), con errores estándar robustos. Es la Tabla 1 del artículo.
- `outputs/graphs/graf1-labor-market.png`: crecimiento porcentual de los
  salarios (gráfico `dygraphs` exportado con `webshot`).
- `outputs/graphs/graf2-labor-market.png`: crecimiento porcentual del coste
  laboral total (salarios más seguridad social).
- `outputs/graphs/graf1-labor-market.html` y `graf2-labor-market.html`:
  versiones interactivas; no se versionan.
- `outputs/tables/session_info.txt`: registro de la corrida.

El pipeline no copia figuras a `article/images/`; una figura corregida se
copia a mano.

## Verificación

Corrida del 2026-11-29: `Rscript MASTER.R` se detiene en el primer paso con
`cannot open URL 'https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2019.zip'`.
El servidor (181.198.1.131) no acepta conexiones en el puerto 443 desde la
red de la adaptación; tampoco responde `www.supercias.gob.ec`. Por eso no se
pudieron regenerar el panel, la tabla ni las figuras.

Lo que sí se comprobó: las PNG versionadas de `outputs/graphs/` son
idénticas byte a byte a `article/images/graf1-labor-market.png` y
`graf2-labor-market.png`, y los cuatro scripts se analizan sin errores en R
4.5.2. La Tabla 1 del artículo (`article/index.md`) no tiene una copia
versionada de `Tablas_EQ.txt` con la que compararla.

## Material archivado

- `documentation/archive/report/texto-articulo.Rmd` y `refs.bib`: texto del
  artículo en R Markdown, sin código de análisis (solo incluye las dos
  figuras desde la antigua carpeta `images/`).

## Historial del repositorio

Antes de la plantilla, todo el análisis estaba en
`code/efectos_flexibilizacion_laboral_analisis.R`, que escribía en `images/`
y `tables/`. En la adaptación se dividió sin cambiar la lógica:

- líneas 7 a 43 (descarga) en `code/cleaning/00_download_supercias.R`;
- líneas 45 a 843 (lectura, unión, variables, PIB, IPC, filtros y
  winsorización) en `code/cleaning/01_clean_supercias_panel.R`, que ahora
  guarda `data/final/masterdata.rds` al final;
- líneas 844 a 1062 (modelos, diagnósticos y tabla) en
  `code/analysis/01_estimate_labor_cost_models.R`;
- líneas 1063 a 1194 (gráficos) en `code/analysis/02_plot_labor_cost_growth.R`.

Los dos scripts de análisis cargan al inicio los paquetes que el script
original ya tenía cargados en ese punto, en el mismo orden, porque `plyr` se
cargaba después de `dplyr` y enmascara funciones como `mutate()`. También se
quitaron `remove.packages("dplyr")` e `install.packages("dplyr")`, que
desinstalaban y reinstalaban dplyr a mitad del script, y
`webshot::install_phantomjs()`.

El [repositorio original](https://github.com/Joseluissola/Labor-market-analysis-in-Ecuador)
está en el perfil de GitHub del [autor](https://github.com/Joseluissola).
