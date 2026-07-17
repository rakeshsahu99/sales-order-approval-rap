@AccessControl.authorizationCheck: #CHECK
@Analytics.query: true
@EndUserText.label: 'Sales Order Analytics - Value by Region/Status'

@UI.chart: [{
  chartType: #COLUMN,
  dimensions: ['Region'],
  measures: ['TotalOrderAmount']
}]

define view entity ZC_SalesOrderAnalytics
  as select from ZI_SalesOrder
{
      @Analytics.dimension: true
      @UI.selectionField: [{ position: 10 }]
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_RegionVH', element: 'Region' } }]
      Region,

      @Analytics.dimension: true
      @UI.selectionField: [{ position: 20 }]
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_StatusVH', element: 'Status' } }]
      Status,

      @Semantics.currencyCode: true
      Currency,

      @Analytics.measure: true
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'Currency'
      @EndUserText.label: 'Total Order Value'
      sum(OrderAmount) as TotalOrderAmount,

      @Analytics.measure: true
      @Aggregation.default: #COUNT
      @EndUserText.label: 'Number of Orders'
      count(distinct OrderId) as OrderCount
}
group by Region, Status, Currency
