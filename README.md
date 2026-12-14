# Flight Network – ABAP Cloud

Proyecto de **ABAP Cloud** (SAP BTP ABAP Environment) sobre el modelo de vuelos de demostración de SAP (`/DMO/`). Reúne en un solo caso las piezas clave del desarrollo backend moderno en ABAP: orientación a objetos, ABAP SQL, Dictionary, excepciones con mensajes, un Business Object RAP con validaciones y control de acceso CDS.

**Stack:** ABAP Cloud · ABAP RESTful Application Programming Model (RAP) · CDS · ABAP SQL · ABAP Development Tools (Eclipse) · SAP BTP ABAP Environment

---

## Qué incluye

| Bloque | Objetos | Conceptos |
|---|---|---|
| **Jerarquía de clases** | `ZCL_FNX_FLIGHT` (abstracta), `ZCL_FNX_PASSENGER_FLIGHT` | Herencia, clase y método abstractos, redefinición, polimorfismo, visibilidad (`READ-ONLY`, `PROTECTED`, `PRIVATE`) |
| **Excepciones** | `ZCX_FNX_FLIGHT_ERROR`, clase de mensajes `ZFNX_MESSAGES` | Excepción estática con mensajes T100, varios ID de texto, atributos que rellenan `&1 &2 &3` |
| **Búsqueda de rutas** | `ZCL_FNX_ROUTE_FINDER` | Self join, `DISTINCT`, `APPENDING CORRESPONDING FIELDS`, carga diferida y tabla hashed |
| **Dictionary** | `ZFNX_S_AIRPORT`, `ZFNX_S_ROUTE`, `ZFNX_T_AIRPORTS` (hashed), `ZFNX_T_ROUTES` (estándar) | Estructuras con elementos de datos, categorías de ampliación, elección del tipo de tabla |
| **RAP** | Tabla `ZFNX_BOOKREQ` + servicio OData UI generado | Campo de solo lectura, determinación, dos validaciones con mensajes de estado, draft, EML |
| **Control de acceso** | `ZI_FNX_AGENCY` + rol CDS | `pfcg_auth` con un objeto de autorización propio |
| **Demo** | `ZCL_FNX_DEMO` | Aplicación de consola (`IF_OO_ADT_CLASSRUN`) que prueba todo lo anterior |

## Estructura del repositorio

```
src/
├── 01_dictionary/        Estructuras, tipos de tabla y clase de mensajes
├── 02_classes/           Clases, excepción y demo de consola
├── 03_rap/               Tabla, añadidos a la behavior definition e implementación
└── 04_access_control/    Vista CDS, rol de acceso y objeto de autorización
```

> El código está en archivos de texto para leerlo y copiarlo en ADT. No es un repositorio en formato abapGit.

---

## Decisiones de diseño

### Jerarquía de clases

- `ZCL_FNX_FLIGHT` es **abstracta**: no tiene sentido crear "un vuelo" genérico. Define el método abstracto `get_load_factor`, porque cada tipo de vuelo calcula la ocupación a su manera.
- El constructor **valida los datos al crear el objeto**: si la conexión o el vuelo no existen, lanza la excepción. Nunca existe un objeto en un estado inválido.
- Los atributos públicos son `READ-ONLY`. `plane_type` es `PROTECTED` (lo usa la subclase) y las plazas son `PRIVATE`.
- La subclase **reutiliza** la descripción de la superclase con `super->get_description( )` y le añade la ocupación.
- En la demo, la variable es de tipo `REF TO zcl_fnx_flight` pero apunta a un vuelo de pasajeros: el método que se ejecuta es el redefinido (**polimorfismo**).

### Excepción con mensajes T100

- Hereda de `CX_STATIC_CHECK`: quien llama **está obligado** a tratarla o declararla.
- Dos ID de texto (`connection_not_found`, `flight_not_found`) para distinguir el error sin crear dos clases.
- `attr1..attr3` apuntan a atributos de la excepción, que rellenan los marcadores del mensaje. Resultado: `No flight LH 0400 on 19000101`.

### Búsqueda de rutas

- Directos y con una escala en **dos SELECT**: la segunda añade sus filas con `APPENDING` en lugar de sustituir las de la primera.
- La escala es un **self join** de `/DMO/CONNECTION`: la llegada del primer tramo es la salida del segundo. Cada tramo puede ser de una aerolínea distinta.
- Los nombres de aeropuerto se guardan en una **tabla hashed** que se carga la primera vez que se necesita (carga diferida). Las siguientes búsquedas por clave no van a la base de datos y tardan lo mismo con 10 aeropuertos que con un millón.

### Business Object RAP

Solicitudes de reserva de plazas en un vuelo, generadas con el asistente **OData UI Service** a partir de la tabla `ZFNX_BOOKREQ`, y ampliadas con:

- **`Status` de solo lectura**: lo pone el sistema, nunca el usuario.
- **Determinación `setStatusRequested`** (*on save*, solo en *create*): las solicitudes nuevas empiezan en estado `R`. Usa `IN LOCAL MODE` para poder escribir un campo de solo lectura.
- **Validación `validateFlight`**: el vuelo debe existir en `/DMO/FLIGHT`.
- **Validación `validateSeats`**: al menos una plaza, y no más que las plazas libres del vuelo (`seats_max - seats_occupied`, calculado en la propia SELECT).
- **Mensajes de estado** (`%state_area`): con draft, cada validación borra sus mensajes anteriores antes de volver a comprobar, para que no se acumulen errores ya corregidos.
- Las validaciones también se ejecutan en `Prepare`, así el usuario ve los errores al pulsar *Guardar* en el borrador.

### Control de acceso CDS

- La vista `ZI_FNX_AGENCY` tiene `#CHECK`, y su rol filtra las agencias por **país** según el objeto de autorización propio `ZFNX_AGCY`.
- La restricción se aplica en la base de datos: cualquier consumidor de la vista (OData, ABAP SQL, otra vista) solo ve las filas permitidas, sin programar comprobaciones.

---

## Cómo ejecutarlo

1. Necesitas una **SAP BTP ABAP Environment** (sirve la cuenta trial gratuita) y Eclipse con ABAP Development Tools.
2. Si `/DMO/FLIGHT` está vacía, ejecuta con F9 la clase `/DMO/CL_FLIGHT_DATA_GENERATOR`.
3. Crea un paquete y los objetos **en este orden** (cada uno depende de los anteriores):
   1. Clase de mensajes `ZFNX_MESSAGES` ([textos](src/01_dictionary/zfnx_messages.md)).
   2. Estructuras `ZFNX_S_AIRPORT` y `ZFNX_S_ROUTE`, y después los [tipos de tabla](src/01_dictionary/table_types.md).
   3. `ZCX_FNX_FLIGHT_ERROR` → `ZCL_FNX_FLIGHT` → `ZCL_FNX_PASSENGER_FLIGHT` → `ZCL_FNX_ROUTE_FINDER` → `ZCL_FNX_DEMO`.
   4. Tabla `ZFNX_BOOKREQ` → clic derecho → *Generate ABAP Repository Objects* → *OData UI Service*. Después añade a la behavior definition las líneas de [`zr_fnx_bookreq.bdef.additions.asbdef`](src/03_rap/zr_fnx_bookreq.bdef.additions.asbdef), crea los métodos con Ctrl+1 e implementa como en [`zbp_r_fnx_bookreq.locals_imp.abap`](src/03_rap/zbp_r_fnx_bookreq.locals_imp.abap).
   5. Campo y objeto de autorización, vista `ZI_FNX_AGENCY` y su rol ([instrucciones](src/04_access_control/authorization_object.md)).
4. Ejecuta `ZCL_FNX_DEMO` con **F9**.
5. Publica el service binding del BO RAP y abre la vista previa de Fiori para crear solicitudes.

> Comprueba con F2 los nombres de los elementos de datos de `/DMO/` y de los campos que genera el asistente RAP (por ejemplo `CarrierID`): pueden variar según la versión del sistema.

### Qué debe mostrar la demo

```
--- 1. Valid flight
<aerolínea> <conexión> <fecha>: <origen> -> <destino> (<avión>) - <ocupadas>/<máximo> seats (<x> %)
--- 2. Connection that does not exist
Connection ZZ 9999 does not exist
--- 3. Existing connection, date without flight
No flight <aerolínea> <conexión> on 19000101
--- 4. Routes FRA -> JFK
Direct  ...
1 stop  ... via ...
```

---

## Lo que aprendí

- Diseñar jerarquías de clases donde **el objeto se valida al nacer**, y usar clases abstractas cuando una parte del comportamiento depende del tipo.
- Crear excepciones **con significado**: mensajes reutilizables, varios textos en una misma clase y datos del error en atributos.
- Escribir ABAP SQL que **resuelve en la base de datos** lo que se pueda (joins, cálculos, `DISTINCT`) y elegir el tipo de tabla interna según cómo se va a acceder a los datos.
- Ampliar un BO RAP generado con lógica de negocio: determinaciones, validaciones, mensajes de estado y draft.
- Proteger datos con **controles de acceso CDS** en lugar de comprobaciones dispersas en el código.
