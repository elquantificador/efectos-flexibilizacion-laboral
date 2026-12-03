# Documentación

## Propósito

Reúne lo que explica el artículo sin ser dato ni código.

## Contenido

- `ficha.md`: datos propios del artículo (título, autoría, fuentes, método,
  estado).
- `fuentes.csv`: manifiesto de fuentes con su enlace oficial y el archivo que
  produce cada descarga.
- `formatos_archivos.csv`: formato contable de cada uno de los 52 archivos
  de balances (columnas `archivo`, `anio`, `parte`, `formato`, `columnas`,
  `empresas`). La limpieza lo usa para elegir las cuentas de cada archivo.
- `cuentas_conceptos.csv`: qué cuentas suman cada concepto contable del
  modelo en cada formato, con la descripción del catálogo de SUPERCIAS
  (columnas `formato`, `concepto`, `cuenta`, `descripcion`).
- `archive/`: versión anterior del texto del artículo, sin cambios.

## Convención de nombres

Archivos en `snake_case`. El material archivado conserva su nombre.
