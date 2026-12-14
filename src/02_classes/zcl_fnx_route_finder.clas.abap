"! Finds routes between two airports: direct flights and flights with one stop.
CLASS zcl_fnx_route_finder DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    "! Direct routes and routes with one stop (any airline on each leg),
    "! sorted by number of stops and airline.
    METHODS get_routes
      IMPORTING
        i_from          TYPE /dmo/airport_from_id
        i_to            TYPE /dmo/airport_to_id
      RETURNING
        VALUE(r_routes) TYPE zfnx_t_routes.

    "! Airport name. Airports are read from the database only once.
    METHODS get_airport_name
      IMPORTING
        i_airport_id  TYPE /dmo/airport_id
      RETURNING
        VALUE(r_name) TYPE /dmo/airport_name.

  PROTECTED SECTION.
  PRIVATE SECTION.
    " Hashed table: loaded once, read many times by the full key
    DATA airports TYPE zfnx_t_airports.
ENDCLASS.


CLASS zcl_fnx_route_finder IMPLEMENTATION.

  METHOD get_routes.
    " 1. Direct flights
    SELECT FROM /dmo/connection
      FIELDS DISTINCT
             airport_from_id,
             airport_to_id,
             carrier_id    AS carrier_leg1,
             connection_id AS connection_leg1
      WHERE airport_from_id = @i_from
        AND airport_to_id   = @i_to
      INTO CORRESPONDING FIELDS OF TABLE @r_routes.

    " 2. One stop: leg 1 arrives where leg 2 departs (self join)
    SELECT FROM /dmo/connection AS leg1
      INNER JOIN /dmo/connection AS leg2
        ON leg2~airport_from_id = leg1~airport_to_id
      FIELDS DISTINCT
             leg1~airport_from_id,
             leg1~airport_to_id    AS airport_via_id,
             leg2~airport_to_id,
             leg1~carrier_id       AS carrier_leg1,
             leg1~connection_id    AS connection_leg1,
             leg2~carrier_id       AS carrier_leg2,
             leg2~connection_id    AS connection_leg2
      WHERE leg1~airport_from_id = @i_from
        AND leg2~airport_to_id   = @i_to
      APPENDING CORRESPONDING FIELDS OF TABLE @r_routes.

    " Routes with a stop airport have one stop
    DATA(one_stop) = VALUE zfnx_s_route( stops = 1 ).
    MODIFY r_routes FROM one_stop
      TRANSPORTING stops
      WHERE airport_via_id IS NOT INITIAL.

    SORT r_routes BY stops carrier_leg1 connection_leg1.
  ENDMETHOD.


  METHOD get_airport_name.
    " Lazy loading: the first call fills the buffer
    IF airports IS INITIAL.
      SELECT FROM /dmo/airport
        FIELDS airport_id, name, city, country
        INTO CORRESPONDING FIELDS OF TABLE @airports.
    ENDIF.

    " Access by the primary (hashed) key: constant time
    r_name = VALUE #( airports[ KEY primary_key airport_id = i_airport_id ]-name OPTIONAL ).
  ENDMETHOD.

ENDCLASS.
