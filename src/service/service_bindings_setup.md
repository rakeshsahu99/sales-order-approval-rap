# Service Bindings

Like the database table, a Service Binding is created via an ADT wizard
(File > New > Other ABAP Repository Object > Service Binding) rather than
authored as flat text — this note documents the exact settings to enter.

## ZUI_SALESORDER_O4
- Service Definition: `ZUI_SALESORDER_O4`
- Binding Type: **ODATA V4 - UI**
- Binding Name: `ZUI_SALESORDER_O4`
- Once activated, click **Publish**, then **Preview** to launch the
  generated List Report → Object Page app (order entry + Approve/Reject).

## ZUI_SALESORDER_ANALYTICS_O4
- Service Definition: `ZUI_SALESORDER_ANALYTICS_O4`
- Binding Type: **ODATA V4 - UI**
- Binding Name: `ZUI_SALESORDER_ANALYTICS_O4`
- Publish, then Preview to launch the Analytical List Page / chart app
  showing total order value by region, filterable by status.

Both apps can also be wired into a single Fiori Launchpad site later as a
polish step — not required for the MVP.
