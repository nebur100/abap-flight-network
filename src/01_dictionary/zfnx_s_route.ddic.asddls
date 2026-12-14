@EndUserText.label : 'Flight route: direct or with one stop'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
define structure zfnx_s_route {
  airport_from_id : /dmo/airport_from_id;
  airport_via_id  : /dmo/airport_id;
  airport_to_id   : /dmo/airport_to_id;
  carrier_leg1    : /dmo/carrier_id;
  connection_leg1 : /dmo/connection_id;
  carrier_leg2    : /dmo/carrier_id;
  connection_leg2 : /dmo/connection_id;
  stops           : abap.int1;
}
