@AbapCatalog.sqlViewName: 'ZISALESORDER'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Order - Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #TRANSACTIONAL
}
define root view entity ZI_SalesOrder
  as select from zsalesorder
{
  key order_id             as OrderId,
      order_number         as OrderNumber,
      customer_id          as CustomerId,
      customer_name        as CustomerName,
      region               as Region,
      sales_rep            as SalesRep,

      @Semantics.amount.currencyCode: 'Currency'
      order_amount         as OrderAmount,

      @Semantics.currencyCode: true
      currency             as Currency,

      order_date           as OrderDate,
      status               as Status,

      @Semantics.systemDateTime.lastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed   as LocalLastChanged,

      /* Standard RAP admin fields */
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at             as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by        as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at         as LastChangedAt
}
