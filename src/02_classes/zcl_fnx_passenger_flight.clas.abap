"! Passenger flight: load factor = occupied seats / maximum seats.
CLASS zcl_fnx_passenger_flight DEFINITION
  PUBLIC
  INHERITING FROM zcl_fnx_flight
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        i_carrier_id    TYPE /dmo/carrier_id
        i_connection_id TYPE /dmo/connection_id
        i_flight_date   TYPE /dmo/flight_date
      RAISING
        zcx_fnx_flight_error.

    METHODS get_load_factor REDEFINITION.
    METHODS get_description REDEFINITION.

  PROTECTED SECTION.
  PRIVATE SECTION.
    " Only this class can access them
    DATA seats_max      TYPE /dmo/plane_seats_max.
    DATA seats_occupied TYPE /dmo/plane_seats_occupied.
ENDCLASS.


CLASS zcl_fnx_passenger_flight IMPLEMENTATION.

  METHOD constructor.
    " The superclass constructor must be called before using inherited attributes
    super->constructor( i_carrier_id    = i_carrier_id
                        i_connection_id = i_connection_id
                        i_flight_date   = i_flight_date ).

    " The superclass already checked that the flight exists
    SELECT SINGLE FROM /dmo/flight
      FIELDS seats_max, seats_occupied
      WHERE carrier_id    = @carrier_id
        AND connection_id = @connection_id
        AND flight_date   = @flight_date
      INTO ( @seats_max, @seats_occupied ).
  ENDMETHOD.


  METHOD get_load_factor.
    IF seats_max > 0.
      r_percent = seats_occupied * 100 / seats_max.
    ENDIF.
  ENDMETHOD.


  METHOD get_description.
    " Reuse the superclass text and add the passenger-specific part
    r_description = |{ super->get_description( ) } - | &&
                    |{ seats_occupied }/{ seats_max } seats | &&
                    |({ get_load_factor( ) DECIMALS = 1 } %)|.
  ENDMETHOD.

ENDCLASS.
