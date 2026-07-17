@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'Sales Order - Consumption View'

@UI: {
  headerInfo: {
    typeName: 'Sales Order',
    typeNamePlural: 'Sales Orders',
    title: { type: #STANDARD, value: 'OrderNumber' }
  },
  presentationVariant: [{ sortOrder: [{ by: 'OrderDate', direction: #DESC }] }]
}

define root view entity ZC_SalesOrder
  provider contract transactional_query
  as projection on ZI_SalesOrder
{
      @UI.facet: [
        { id: 'Order', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'Order Details', position: 10 }
      ]

  key OrderId,

      @UI.identification: [{ position: 10 }]
      @UI.lineItem: [{ position: 10 }]
      @UI.selectionField: [{ position: 10 }]
      OrderNumber,

      @UI.identification: [{ position: 20 }]
      @UI.lineItem: [{ position: 20 }]
      @UI.selectionField: [{ position: 20 }]
      CustomerId,

      @UI.identification: [{ position: 30 }]
      @UI.lineItem: [{ position: 30 }]
      CustomerName,

      @UI.identification: [{ position: 40 }]
      @UI.lineItem: [{ position: 40 }]
      @UI.selectionField: [{ position: 30 }]
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_RegionVH', element: 'Region' } }]
      Region,

      @UI.identification: [{ position: 50 }]
      @UI.lineItem: [{ position: 50 }]
      SalesRep,

      @UI.identification: [{ position: 60 }]
      @UI.lineItem: [{ position: 60, importance: #HIGH }]
      OrderAmount,

      @Semantics.currencyCode: true
      Currency,

      @UI.identification: [{ position: 70 }]
      @UI.lineItem: [{ position: 70 }]
      OrderDate,

      @UI.identification: [{ position: 80 }]
      @UI.lineItem: [{ position: 80, criticality: 'StatusCriticality' }]
      @UI.selectionField: [{ position: 40 }]
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_StatusVH', element: 'Status' } }]
      Status,

      /* Non-persisted UI-only field driving the traffic-light color on Status */
      case Status
        when 'RJ' then '1'   " Red
        when 'PA' then '2'   " Yellow
        when 'AP' then '3'   " Green
        else '0'
      end as StatusCriticality,

      LocalLastChangedAt,
      LocalLastChanged,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt

}
