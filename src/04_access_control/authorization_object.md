# Objeto de autorización ZFNX_AGCY

Se crean en ADT antes del control de acceso (New → Other ABAP Repository Object → Cloud Identity and Access Management).

1. **Authorization Field** `ZFNX_LAND`: elemento de datos `LAND1` (país).
2. **Authorization Object** `ZFNX_AGCY` con dos campos:
   - `ZFNX_LAND`
   - `ACTVT`, con la actividad permitida `03` (visualizar).

## Cómo se lee el control de acceso

> El usuario puede leer las agencias de los países que tenga autorizados en `ZFNX_AGCY` con actividad 03.

A la izquierda de `=` va la columna de la vista (`CountryCode`); dentro de `pfcg_auth`, el objeto, el campo de autorización y el filtro de actividad.

## Cómo probarlo

- Vista previa de datos (F8) sobre `ZI_FNX_AGENCY`: sin la autorización no se ve ninguna fila. Eso indica que el control funciona.
- Para ver datos, el objeto tiene que estar en un IAM App y un Business Catalog asignados a un rol de negocio de tu usuario, con los países permitidos.
