# CDEBite data inventory

This inventory records what the project brief explicitly tells us about each source. It is the basis for connector design, raw storage paths, dbt staging models, and data quality checks. Unknown details remain marked as unknown until we can inspect the real datasets.

## Scope count to confirm

The brief says “eleven entities,” but it enumerates six PostgreSQL tables, two S3 datasets, and four Google Sheets. Counting each spreadsheet as one dataset gives twelve. Confirm with the teaching team whether one of the four trackers is outside the required scope or whether the total should be twelve.

## Source summary

| Source | Entities | Format | Change pattern described by the brief | Access status |
| --- | --- | --- | --- | --- |
| Supabase PostgreSQL | Users, Restaurants, Orders, Order_Items, Payments, Couriers | Relational tables | Several tables have `updated_at`; the brief does not specify change tracking for every table | Not yet verified |
| AWS source S3 | App_Events, Driver_gps_pings | Partitioned Parquet | Partitioned by `year/month/day`; late-arriving partitions are expected | Readable in the Frankfurt AWS console. Both prefixes were copied to `s3://cdebite-datalake-rashahmed-20261223-4827/raw/source/cdebite/` (62 objects, 13.5 MB, no failures). Not yet profiled or loaded into Snowflake. CLI/runtime auth and SSM access remain unresolved |
| Google Sheets | `support_refunds_disputes`, `restuarant_commission_contracts`, `marketing_campaigns_promos`, `courier_shifts_incentives` | Spreadsheets (`Sheet1` in each copy) | Described as static datasets | Copies are present in the student's private Google Drive; API access setup still needed |

## PostgreSQL entities

| Entity | Primary key | Candidate incremental cursor | Key cleanup / validation needs |
| --- | --- | --- | --- |
| Users | `user_id` | `updated_at` | Trim names/cities/status; lowercase and trim email; validate signup/update timestamps |
| Restaurants | `restaurant_id` | `updated_at` | Normalize name/cuisine/city; validate coordinates, prep time, and active flag |
| Orders | `order_id` | `updated_at` | Normalize status/promo code; validate money totals and event timestamp ordering |
| Order_Items | `order_item_id` | `created_at` (candidate; confirm whether rows can change) | Validate positive quantity and reconcile `line_total` with quantity and unit price |
| Payments | `payment_id` | `updated_at` | Preserve attempts; normalize statuses/methods/currency; check provider references and amounts |
| Couriers | `courier_id` | `created_at` (candidate; confirm whether rows can change) | Trim names/cities; normalize vehicle type; validate creation timestamp |

`updated_at` is not present in the brief for `Order_Items` or `Couriers`. The proposed cursors for those tables are provisional: we must confirm whether these entities are append-only or can be updated before relying on incremental extraction.

## S3 Parquet entities

| Entity | Primary key | Event time | Arrival time | Partition fields |
| --- | --- | --- | --- | --- |
| App_Events | `event_id` | `event_timestamp` | `ingested_at` | `year`, `month`, `day` |
| Driver_gps_pings | `ping_id` | `ping_timestamp` | `received_at` | `year`, `month`, `day` |

Event time describes when something happened. Arrival time describes when the platform received it. We should use the partition columns to find candidate files, but use arrival time and a configurable lookback window to pick up late data. Deduplication should use the entity key and a documented winner rule, such as latest arrival time, after inspecting actual duplicates.

## Google Sheets

The four private copies are present in the `CAPSTONE PROJECT` folder. Each has one tab named `Sheet1`. The shared originals remain separate. The schemas below come from the header rows in the copies; field meanings and update behavior still need confirmation where noted.

| Copy name | Tab | Primary key candidate | Header fields |
| --- | --- | --- | --- |
| `Copy of support_refunds_disputes` | `Sheet1` | `ticket_id` | `ticket_id`, `order_id`, `reason`, `refund_amount`, `status`, `created_at` |
| `Copy of restuarant_commission_contracts` | `Sheet1` | `contract_id` | `contract_id`, `restaurant_id`, `restaurant_name`, `commission_pct`, `onboarding_fee`, `effective_from`, `effective_to` |
| `Copy of marketing_campaigns_promos` | `Sheet1` | `campaign_promo_id` | `campaign_promo_id`, `campaign_name`, `promo_code`, `discount_type`, `discount_value`, `min_order_subtotal`, `start_date`, `end_date`, `target_city` |
| `Copy of courier_shifts_incentives` | `Sheet1` | `shift_id` | `shift_id`, `courier_id`, `city`, `vehicle_type`, `shift_start_ts`, `shift_end_ts`, `base_hourly_rate`, `peak_bonus_per_order` |

The exact copied commission tracker filename contains the spelling `restuarant`; preserve the source name in provenance, while using a consistently spelled canonical model name in code if we normalize it.

Because the brief calls these datasets static, the initial plan is to ingest versioned snapshots and use a content hash to detect changes. A new copy of a tracker load should not overwrite the earlier raw snapshot.

## Raw-layer contract

- Keep source field names and values unchanged in raw data. Apply name, casing, timestamp, and null standardization in dbt staging models.
- Store Postgres and Sheets extracts as Parquet and preserve source S3 Parquet files or their values in the raw layer.
- Record provenance for each batch: source system, entity/table or spreadsheet/tab, extraction time in UTC, batch ID, and source cursor or partition window.
- Make retries safe with deterministic batch IDs and idempotent object paths. A retry of the same extraction window should not create a second logical copy.
- Keep secrets out of files and logs. Read credentials from the approved runtime secret source once access is granted.

## Open questions for source inspection

1. Is each `Sheet1` a single table, and are the candidate key columns unique?
2. Are `Order_Items` and `Couriers` append-only, or can existing rows be updated/deleted?
3. What timestamp formats, timezone assumptions, currencies, and null conventions appear in the source data?
4. What is the correct deduplication winner when a payment, event, or GPS ping has repeated keys?
5. How far back can S3 partitions arrive late, and are source object keys overwritten?
