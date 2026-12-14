"! Console demo: run with F9 in ADT.
CLASS zcl_fnx_demo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS zcl_fnx_demo IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    " Static type is the abstract superclass: polymorphism
    DATA flight TYPE REF TO zcl_fnx_flight.
    DATA error  TYPE REF TO zcx_fnx_flight_error.

    " Any existing flight from the demo data (avoids hard-coded dates)
    SELECT SINGLE FROM /dmo/flight
      FIELDS carrier_id, connection_id, flight_date
      INTO @DATA(sample).

    IF sy-subrc <> 0.
      out->write( 'No data in /DMO/FLIGHT. Run class /DMO/CL_FLIGHT_DATA_GENERATOR first.' ).
      RETURN.
    ENDIF.

    out->write( `--- 1. Valid flight` ).
    TRY.
        flight = NEW zcl_fnx_passenger_flight( i_carrier_id    = sample-carrier_id
                                               i_connection_id = sample-connection_id
                                               i_flight_date   = sample-flight_date ).
        " Calls the redefined method of the subclass
        out->write( flight->get_description( ) ).
      CATCH zcx_fnx_flight_error INTO error.
        out->write( error->get_text( ) ).
    ENDTRY.

    out->write( `--- 2. Connection that does not exist` ).
    TRY.
        flight = NEW zcl_fnx_passenger_flight( i_carrier_id    = 'ZZ'
                                               i_connection_id = '9999'
                                               i_flight_date   = sample-flight_date ).
      CATCH zcx_fnx_flight_error INTO error.
        out->write( error->get_text( ) ).
    ENDTRY.

    out->write( `--- 3. Existing connection, date without flight` ).
    TRY.
        flight = NEW zcl_fnx_passenger_flight( i_carrier_id    = sample-carrier_id
                                               i_connection_id = sample-connection_id
                                               i_flight_date   = '19000101' ).
      CATCH zcx_fnx_flight_error INTO error.
        out->write( error->get_text( ) ).
    ENDTRY.

    out->write( `--- 4. Routes FRA -> JFK` ).
    DATA(finder) = NEW zcl_fnx_route_finder( ).
    DATA(routes) = finder->get_routes( i_from = 'FRA'
                                       i_to   = 'JFK' ).

    IF routes IS INITIAL.
      out->write( 'No routes found' ).
    ENDIF.

    LOOP AT routes INTO DATA(route).
      IF route-stops = 0.
        out->write( |Direct  { route-carrier_leg1 } { route-connection_leg1 }| ).
      ELSE.
        out->write( |1 stop  { route-carrier_leg1 } { route-connection_leg1 } + | &&
                    |{ route-carrier_leg2 } { route-connection_leg2 } | &&
                    |via { route-airport_via_id } ({ finder->get_airport_name( route-airport_via_id ) })| ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
