"! Exception for flights or connections that do not exist.
"! Uses T100 messages of message class ZFNX_MESSAGES.
CLASS zcx_fnx_flight_error DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_t100_message.
    INTERFACES if_t100_dyn_msg.

    " 001: Connection &1 &2 does not exist
    CONSTANTS:
      BEGIN OF connection_not_found,
        msgid TYPE symsgid VALUE 'ZFNX_MESSAGES',
        msgno TYPE symsgno VALUE '001',
        attr1 TYPE scx_attrname VALUE 'CARRIER_ID',
        attr2 TYPE scx_attrname VALUE 'CONNECTION_ID',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF connection_not_found.

    " 002: No flight &1 &2 on &3
    CONSTANTS:
      BEGIN OF flight_not_found,
        msgid TYPE symsgid VALUE 'ZFNX_MESSAGES',
        msgno TYPE symsgno VALUE '002',
        attr1 TYPE scx_attrname VALUE 'CARRIER_ID',
        attr2 TYPE scx_attrname VALUE 'CONNECTION_ID',
        attr3 TYPE scx_attrname VALUE 'FLIGHT_DATE',
        attr4 TYPE scx_attrname VALUE '',
      END OF flight_not_found.

    DATA carrier_id    TYPE /dmo/carrier_id READ-ONLY.
    DATA connection_id TYPE /dmo/connection_id READ-ONLY.
    DATA flight_date   TYPE /dmo/flight_date READ-ONLY.

    METHODS constructor
      IMPORTING
        textid        LIKE if_t100_message=>t100key OPTIONAL
        previous      LIKE previous OPTIONAL
        carrier_id    TYPE /dmo/carrier_id OPTIONAL
        connection_id TYPE /dmo/connection_id OPTIONAL
        flight_date   TYPE /dmo/flight_date OPTIONAL.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS zcx_fnx_flight_error IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).

    " Attributes fill the placeholders &1 &2 &3 of the message
    me->carrier_id    = carrier_id.
    me->connection_id = connection_id.
    me->flight_date   = flight_date.

    CLEAR me->textid.
    IF textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
