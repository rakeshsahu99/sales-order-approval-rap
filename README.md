# Sales Order Analytics & Approval App

A custom **ABAP Cloud / RAP** application simulating a sales order approval
workflow with embedded analytics. Sales reps create orders; orders above a
configurable threshold require manager approval before processing; a
manager-facing analytical view shows order value/status broken down by
region.

**Stack:** ABAP Cloud · RAP (Managed BO) · CDS View Entities · CDS
Analytical Query · CDS Access Control · OData V4 · Fiori Elements
(List Report/Object Page + Analytical List Page) · EML

## Repository layout (abapGit format)

```
src/
├── table/
│   ├── ZSALESORDER_setup.md      # DB table fields (created via ADT wizard)
│   └── value_help_setup.md       # ZREGION_VH / ZSTATUS_VH fixed-value tables
├── ddl/
│   ├── zi_salesorder.ddls.asddls          # Interface View
│   ├── zc_salesorder.ddls.asddls          # Consumption View (UI annotations)
│   ├── zc_salesorder.ddlx.asddlxs         # Metadata extension (Approve/Reject buttons)
│   ├── zc_salesorder_analytics.ddls.asddls # Analytical Query
│   ├── zi_regionvh.ddls.asddls            # Region value help
│   └── zi_statusvh.ddls.asddls            # Status value help
├── dcl/
│   └── zc_salesorder.dcls.asdcls          # CDS Access Control
├── bdef/
│   ├── zi_salesorder.bdef.asbdef          # Behavior definition
│   ├── zc_salesorder.bdef.asbdef          # Projection behavior definition
│   └── zbp_i_salesorder.clas.abap         # Behavior implementation class
├── exception/
│   └── zcx_salesord_invalid.clas.abap     # Custom exception class
├── report/
│   └── zr_salesorder_bulk_approve.prog.abap # EML demo: bulk approve via code
└── service/
    ├── zui_salesorder_o4.srvd.assrvd
    ├── zui_salesorder_analytics_o4.srvd.assrvd
    └── service_bindings_setup.md          # Service binding settings (ADT wizard)
```

## Data model

`ZSALESORDER`: order_id (UUID key), order_number, customer_id,
customer_name, region (NA/EMEA/APAC), sales_rep, order_amount, currency,
order_date, status (`NW` New · `PA` Pending Approval · `AP` Approved ·
`RJ` Rejected), plus standard RAP admin/ETag fields.

## Business logic

| Element | Logic |
|---|---|
| Determination `setInitialStatus` | On create, set `Status = 'NW'` |
| Determination `flagForApproval` | On `OrderAmount` change, set `Status = 'PA'` if amount exceeds the threshold (50,000, hardcoded constant) |
| Validation `validateAmount` | Reject save if `OrderAmount <= 0` |
| Validation `validateApprovalState` | Backstop against skipping the workflow (direct AP/RJ writes) |
| Action `approve` | Only valid from `PA` → sets `AP` |
| Action `reject` | Only valid from `PA` → sets `RJ` |

Approve/Reject use `action ( features : instance )` with a
`get_instance_features` handler, so the buttons are **dynamically
disabled in the Fiori UI** unless `Status = 'PA'` — not just blocked
server-side.

## Access control

Row-level authorization via CDS DCL: a sales rep only ever sees their own
orders (`SalesRep = $session.user`); managers see everything in the
region(s) granted by a custom authorization object `Z_SALES_REG`
(field `REGION`, activities 01/02/03) assigned through PFCG.

## Setup order

1. **DB table** → `ZSALESORDER` (see `src/table/ZSALESORDER_setup.md`), plus the two value-help tables
2. **CDS interface + consumption views** → activate, test with sample data in Data Preview
3. **Behavior definition skeleton** → get create/update/delete working via Fiori preview
4. **Determinations + validations** → test in ADT/Fiori preview
5. **Actions with preconditions** → test the approve/reject flow end to end
6. **CDS access control** → verify rep vs. manager visibility
7. **Analytical query + chart**
8. **EML report** (`ZR_SALESORDER_BULK_APPROVE`)
9. Service bindings → publish → Fiori preview

## Resume description

> **Sales Order Analytics & Approval App** | ABAP Cloud, RAP, CDS Analytics, Fiori Elements, OData V4, EML
>
> Designed and built a full-stack ABAP Cloud application simulating a sales
> order approval workflow. Implemented a managed RAP business object with
> draft handling, custom actions (Approve/Reject) governed by preconditions,
> determinations for automatic status assignment, and validations enforcing
> business rules (e.g., blocking invalid amounts and out-of-sequence status
> changes). Built a CDS analytical query aggregating order value by region
> and status to power a Fiori Elements analytical chart. Implemented
> row-level data authorization via CDS access controls restricting
> visibility by sales rep/region. Exposed transactional and analytical data
> through two separate OData V4 service bindings and generated Fiori
> Elements List Report/Object Page and Analytical List Page apps. Used EML
> (Entity Manipulation Language) to demonstrate programmatic bulk approval
> outside the UI layer.

## Deploying this repo into your SAP system

This repo is laid out in **abapGit** format (`.abapgit.xml` included).
1. Install the [abapGit](https://abapgit.org) plugin in your system (or use it standalone in Eclipse via the abapGit ADT plugin).
2. Create package `ZSALES_ORDER_APP` in your ABAP Cloud project.
3. Link a new abapGit repo to this GitHub URL, pull.
4. Follow `src/table/ZSALESORDER_setup.md` and `src/service/service_bindings_setup.md` first — the DB table and service bindings are the two object types abapGit can't fully script for you in an ABAP Cloud (Steampunk/embedded) environment; everything else pulls in directly.
5. Activate top-down: table → DDL → DCL → BDEF → classes → service definitions → bindings.

## License

MIT — do whatever you like with it.
