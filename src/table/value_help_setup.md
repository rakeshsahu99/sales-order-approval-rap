# Value Help Tables (fixed values pattern)

Two tiny custom tables back the dropdowns for `Region` and `Status`. Create
both via ADT's Database Table wizard (same reasoning as `ZSALESORDER` —
see `ZSALESORDER_setup.md`), then activate the CDS views in `src/ddl/`.

## ZREGION_VH
| Field | Type | Key |
|---|---|---|
| `client` | `MANDT` | ✔ |
| `region` | `CHAR3` | ✔ |
| `region_text` | `CHAR40` | |

Seed rows: `NA / North America`, `EMEA / Europe, Middle East & Africa`, `APAC / Asia Pacific`.

## ZSTATUS_VH
| Field | Type | Key |
|---|---|---|
| `client` | `MANDT` | ✔ |
| `status` | `CHAR2` | ✔ |
| `status_text` | `CHAR40` | |

Seed rows: `NW / New`, `PA / Pending Approval`, `AP / Approved`, `RJ / Rejected`.

Seed data can be entered directly in ADT's "Data Preview" maintenance mode,
or loaded with a one-off `INSERT` report — either is fine, this data never
changes at runtime.
