# Tipos de tabla (se crean con el editor de formulario de ADT)

En ADT: clic derecho sobre el paquete → New → Other ABAP Repository Object → Dictionary → Table Type.

## ZFNX_T_AIRPORTS — tabla hashed

| Campo | Valor |
|---|---|
| Row Type | Dictionary Type `ZFNX_S_AIRPORT` |
| Access | **Hashed Table** |
| Primary Key | Key Components, **Unique**, componente `AIRPORT_ID` |

**Por qué hashed:** se carga una sola vez y después se consulta muchas veces por la clave completa (`airport_id`). El acceso por clave en una tabla hashed tarda lo mismo con 10 filas que con un millón.

## ZFNX_T_ROUTES — tabla estándar

| Campo | Valor |
|---|---|
| Row Type | Dictionary Type `ZFNX_S_ROUTE` |
| Access | **Standard Table** |
| Primary Key | Empty Key |

**Por qué estándar:** se rellena con `APPEND`, se ordena una vez y se recorre entera con `LOOP`. No hay una clave única natural (puede haber varias rutas iguales con distintos vuelos).
