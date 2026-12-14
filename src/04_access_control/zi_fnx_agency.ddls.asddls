@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Travel agencies (protected by country)'
define view entity ZI_FNX_AGENCY
  as select from /dmo/agency
{
  key agency_id    as AgencyID,
      name         as Name,
      city         as City,
      country_code as CountryCode
}
