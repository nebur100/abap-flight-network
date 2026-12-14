"! Abstract flight: common data of every flight type.
"! Cannot be instantiated; subclasses define how the load factor is calculated.
CLASS zcl_fnx_flight DEFINITION
  PUBLIC
  ABSTRACT
  CREATE PUBLIC.

  PUBLIC SECTION.
    " Consumers can read, but not change, these attributes
    DATA carrier_id    TYPE /dmo/carrier_id READ-ONLY.
    DATA connection_id TYPE /dmo/connection_id READ-ONLY.
    DATA flight_date   TYPE /dmo/flight_date READ-ONLY.
    DATA airport_from  TYPE /dmo/airport_from_id READ-ONLY.
    DATA airport_to    TYPE /dmo/airport_to_id READ-ONLY.

    METHODS constructor
      IMPORTING
        i_carrier_id    TYPE /dmo/carrier_id
        i_connection_id TYPE /dmo/connection_id
        i_flight_date   TYPE /dmo/flight_date
      RAISING
        zcx_fnx_flight_error.

    "! Load factor in percent. Each flight type calculates it its own way.
    METHODS get_load_factor ABSTRACT
      RETURNING VALUE(r_percent) TYPE decfloat16.

    METHODS get_description
      RETURNING VALUE(r_description) TYPE string.

  PROTECTED SECTION.
    " Not visible to consumers, but directly usable by subclasses
    DATA plane_type TYPE /dmo/plane_type_id.

  PRIVATE SECTION.
ENDCLASS.


CLASS zcl_fnx_flight IMPLEMENTATION.

  METHOD constructor.
    carrier_id    = i_carrier_id.
    connection_id = i_connection_id.
    flight_date   = i_flight_date.

    " 1. The connection must exist
    SELECT SINGLE FROM /dmo/connection
      FIELDS airport_from_id, airport_to_id
      WHERE carrier_id    = @i_carrier_id
        AND connection_id = @i_connection_id
      INTO ( @airport_from, @airport_to ).

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_fnx_flight_error
        EXPORTING
          textid        = zcx_fnx_flight_error=>connection_not_found
          carrier_id    = i_carrier_id
          connection_id = i_connection_id.
    ENDIF.

    " 2. And there must be a flight on that date
    SELECT SINGLE FROM /dmo/flight
      FIELDS plane_type_id
      WHERE carrier_id    = @i_carrier_id
        AND connection_id = @i_connection_id
        AND flight_date   = @i_flight_date
      INTO @plane_type.

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_fnx_flight_error
        EXPORTING
          textid        = zcx_fnx_flight_error=>flight_not_found
          carrier_id    = i_carrier_id
          connection_id = i_connection_id
          flight_date   = i_flight_date.
    ENDIF.
  ENDMETHOD.


  METHOD get_description.
    r_description = |{ carrier_id } { connection_id } { flight_date DATE = ISO }: | &&
                    |{ airport_from } -> { airport_to } ({ plane_type })|.
  ENDMETHOD.

ENDCLASS.
