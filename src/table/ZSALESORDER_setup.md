# Database Table: ZSALESORDER

> **Note:** Unlike CDS views, behavior definitions, and classes, a classic ABAP
> Cloud database table cannot be authored as a flat text file — it's created
> in ADT via **File > New > Other ABAP Repository Object > Database Table**,
> which generates a `.tabl.xml` DDIC object under the hood. This file documents
> the exact fields/types to enter in that wizard so the table matches the rest
> of this repo.

## Steps in ADT
1. Right-click package `ZSALES_ORDER_APP` → New → Other ABAP Repository Object → Database Table
2. Name: `ZSALESORDER`, Description: "Sales Order Header"
3. Add fields exactly as below, then activate.

## Fields

| Field | Type | Key | Notes |
|---|---|---|---|
| `client` | `MANDT` | ✔ | Client field |
| `order_id` | `SYSUUID_X16` | ✔ | UUID primary key |
| `order_number` | `CHAR10` | | Human-readable ID, e.g. SO-000123 |
| `customer_id` | `CHAR10` | | |
| `customer_name` | `CHAR40` | | |
| `region` | `CHAR3` | | e.g. NA, EMEA, APAC |
| `sales_rep` | `SYUNAME` | | Creator/owner |
| `order_amount` | `CURR15_2` | | Reference currency field: `currency` |
| `currency` | `CUKY5` | | |
| `order_date` | `DATS` | | |
| `status` | `CHAR2` | | NW=New, PA=Pending Approval, AP=Approved, RJ=Rejected |
| `local_last_changed_at` | `TIMESTAMPL` | | RAP-managed |
| `local_last_changed` | `ABP_LASTCHANGE_TSTMPL` | | ETag / concurrency token |
| `created_by` | `ABP_CREATED_BY` | | |
| `created_at` | `ABP_CREATED_AT` | | |
| `last_changed_by` | `ABP_LOCINSTANCE_LASTCHANGE_TSTMPL` (or `AB_LOCINSTANCE_LASTCHANGE_BY`) | | Standard RAP admin field |
| `last_changed_at` | `ABP_LASTCHANGE_TSTMPL` | | Standard RAP admin field |

Also create the draft table **`ZSALESORDER_D`** the same way, using the
**"Generate Draft Table"** action in ADT on `ZI_SalesOrder` once the interface
view exists (right-click the CDS view → Draft > Generate Draft Table). Don't
hand-build the draft table — let ADT derive it.

## Optional stretch goal: config table
If you want the approval threshold to be configurable instead of hardcoded,
create `ZSALESORD_CFG` with a single row: `threshold_amount CURR15_2`,
`currency CUKY5`. Not required for the MVP — see `zcl_salesord_threshold`
in the behavior implementation for the constant-based version.
