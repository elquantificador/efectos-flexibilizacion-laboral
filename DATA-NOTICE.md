# Aviso sobre datos

Este repositorio descarga datos publicados originalmente por terceros: los
estados financieros de las empresas de la Superintendencia de Compañías,
Valores y Seguros (SUPERCIAS) y la serie de crecimiento del PIB de
datosmacro.expansion.com. LIDE no es titular de esos datos y no los licencia.
Cada fuente mantiene sus propios términos de uso, citación y redistribución.
Consulta `documentation/fuentes.csv` y el sitio de cada institución antes de
reutilizarlos.

Los datos crudos no se versionan en este repositorio: `data/raw/` se llena con
`code/cleaning/00_download_supercias.R`, y el panel de `data/final/` lo
escribe `code/cleaning/01_clean_supercias_panel.R`.

Las tablas y figuras elaboradas por LIDE se distribuyen bajo CC BY-NC 4.0
según `LICENSE-content`, siempre que los términos de las fuentes lo permitan.
Antes de publicar una salida, revisa esos términos y comprueba que no revele
datos personales ni información restringida.

Si eres titular de alguno de estos datos y quieres que lo retiremos, escríbenos
a elquantificador@laboratoriolide.org.
