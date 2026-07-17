@AbapCatalog.sqlViewName: 'ZIREGIONVH'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Region - Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZI_RegionVH
  as select from zregion_vh
{
  key region      as Region,
      region_text as RegionText
}
