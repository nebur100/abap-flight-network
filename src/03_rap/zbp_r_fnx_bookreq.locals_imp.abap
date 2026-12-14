*"* Local types of behavior pool ZBP_R_FNX_BOOKREQ (tab "Local Types").
*"* Generate the empty methods with Ctrl+1 on each determination/validation
*"* in the behavior definition, then paste the implementations.
*"* Adjust the handler class name and the alias (ZrFnxBookreq) if your generator proposed different ones.

CLASS lhc_zr_fnx_bookreq DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR ZrFnxBookreq RESULT result.

    METHODS setStatusRequested FOR DETERMINE ON SAVE
      IMPORTING keys FOR ZrFnxBookreq~setStatusRequested.

    METHODS validateFlight FOR VALIDATE ON SAVE
      IMPORTING keys FOR ZrFnxBookreq~validateFlight.

    METHODS validateSeats FOR VALIDATE ON SAVE
      IMPORTING keys FOR ZrFnxBookreq~validateSeats.
ENDCLASS.


CLASS lhc_zr_fnx_bookreq IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.


  METHOD setStatusRequested.
    " 1. Read the requests being created
    READ ENTITIES OF zr_fnx_bookreq IN LOCAL MODE
      ENTITY ZrFnxBookreq
        FIELDS ( Status ) WITH CORRESPONDING #( keys )
      RESULT DATA(requests).

    " 2. Keep only those without a status
    DELETE requests WHERE Status IS NOT INITIAL.
    IF requests IS INITIAL.
      RETURN.
    ENDIF.

    " 3. Set status R. IN LOCAL MODE is needed because Status is read-only
    MODIFY ENTITIES OF zr_fnx_bookreq IN LOCAL MODE
      ENTITY ZrFnxBookreq
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR request IN requests
                      ( %tky   = request-%tky
                        Status = 'R' ) )
      REPORTED DATA(update_reported).

    reported = CORRESPONDING #( DEEP update_reported ).
  ENDMETHOD.


  METHOD validateFlight.
    DATA flight_exists TYPE abap_bool.

    READ ENTITIES OF zr_fnx_bookreq IN LOCAL MODE
      ENTITY ZrFnxBookreq
        FIELDS ( CarrierID ConnectionID FlightDate ) WITH CORRESPONDING #( keys )
      RESULT DATA(requests).

    LOOP AT requests INTO DATA(request).
      " Clear old messages of this validation (state messages, needed with draft)
      APPEND VALUE #( %tky        = request-%tky
                      %state_area = 'VALIDATE_FLIGHT' ) TO reported-zrfnxbookreq.

      CLEAR flight_exists.
      SELECT SINGLE FROM /dmo/flight
        FIELDS @abap_true
        WHERE carrier_id    = @request-CarrierID
          AND connection_id = @request-ConnectionID
          AND flight_date   = @request-FlightDate
        INTO @flight_exists.

      IF flight_exists = abap_false.
        APPEND VALUE #( %tky = request-%tky ) TO failed-zrfnxbookreq.
        APPEND VALUE #( %tky        = request-%tky
                        %state_area = 'VALIDATE_FLIGHT'
                        %msg        = new_message( id       = 'ZFNX_MESSAGES'
                                                   number   = '002'
                                                   severity = if_abap_behv_message=>severity-error
                                                   v1       = request-CarrierID
                                                   v2       = request-ConnectionID
                                                   v3       = request-FlightDate )
                        %element-FlightDate = if_abap_behv=>mk-on ) TO reported-zrfnxbookreq.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD validateSeats.
    READ ENTITIES OF zr_fnx_bookreq IN LOCAL MODE
      ENTITY ZrFnxBookreq
        FIELDS ( CarrierID ConnectionID FlightDate SeatsRequested ) WITH CORRESPONDING #( keys )
      RESULT DATA(requests).

    LOOP AT requests INTO DATA(request).
      APPEND VALUE #( %tky        = request-%tky
                      %state_area = 'VALIDATE_SEATS' ) TO reported-zrfnxbookreq.

      " 1. At least one seat
      IF request-SeatsRequested <= 0.
        APPEND VALUE #( %tky = request-%tky ) TO failed-zrfnxbookreq.
        APPEND VALUE #( %tky        = request-%tky
                        %state_area = 'VALIDATE_SEATS'
                        %msg        = new_message( id       = 'ZFNX_MESSAGES'
                                                   number   = '003'
                                                   severity = if_abap_behv_message=>severity-error )
                        %element-SeatsRequested = if_abap_behv=>mk-on ) TO reported-zrfnxbookreq.
        CONTINUE.
      ENDIF.

      " 2. Not more than the free seats of the flight
      "    (if the flight does not exist, validateFlight already reports it)
      SELECT SINGLE FROM /dmo/flight
        FIELDS seats_max - seats_occupied AS seats_free
        WHERE carrier_id    = @request-CarrierID
          AND connection_id = @request-ConnectionID
          AND flight_date   = @request-FlightDate
        INTO @DATA(seats_free).

      IF sy-subrc = 0 AND request-SeatsRequested > seats_free.
        APPEND VALUE #( %tky = request-%tky ) TO failed-zrfnxbookreq.
        APPEND VALUE #( %tky        = request-%tky
                        %state_area = 'VALIDATE_SEATS'
                        %msg        = new_message( id       = 'ZFNX_MESSAGES'
                                                   number   = '004'
                                                   severity = if_abap_behv_message=>severity-error
                                                   v1       = seats_free
                                                   v2       = request-CarrierID
                                                   v3       = request-ConnectionID )
                        %element-SeatsRequested = if_abap_behv=>mk-on ) TO reported-zrfnxbookreq.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
