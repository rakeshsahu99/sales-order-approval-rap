@AbapCatalog.sqlViewName: 'ZISTATUSVH'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Status - Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZI_StatusVH
  as select from zstatus_vh
{
  key status      as Status,
      status_text as StatusText
}
