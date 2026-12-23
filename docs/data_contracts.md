# Google Sheets staging contracts

This document defines how the four copied operational trackers enter staging models. The raw layer keeps source headers and values as received. Staging applies the canonical names, types, and cleanup rules below. The rules are design candidates until we profile all rows and confirm source-owner conventions.

## Shared conventions

- Model names use lower snake case and the `stg_` prefix.
- Identifiers stay strings. They contain prefixes or UUID-like values and should not be cast to numbers.
- Text normalization trims leading/trailing whitespace. Normalize categorical values only after profiling all observed values.
- Parse dates and timestamps into typed columns. Do not assume a timezone when the source has no timezone offset.
- Monetary values use a fixed-point decimal type (initially `DECIMAL(12,2)`), never floating point. The trackers have no currency column, so the currency must be confirmed before combining amounts across sources.
- Run uniqueness and referential checks against actual rows before treating candidate IDs as proven keys.

## `support_refunds_disputes` → `stg_support_refunds_disputes`

Source tab: `Sheet1`. Source copy name: `Copy of support_refunds_disputes`.

| Source field | Staging field | Initial type | Standardization and meaning |
| --- | --- | --- | --- |
| `ticket_id` | `ticket_id` | string | Trim; candidate primary key |
| `order_id` | `order_id` | string | Trim; candidate relationship to `stg_orders.order_id` |
| `reason` | `reason` | string | Trim and normalize to lowercase snake case after profiling |
| `refund_amount` | `refund_amount` | `DECIMAL(12,2)` | Parse as fixed-point; currency not stated |
| `status` | `status` | string | Trim and normalize case; profile full accepted-value set before enforcing it |
| `created_at` | `created_at` | timestamp | Parse consistently; source timezone is not stated |

Candidate checks:

- `ticket_id`: `not_null`, `unique`.
- `order_id`, `reason`, `status`, `created_at`: `not_null` unless source-owner confirmation says otherwise.
- `refund_amount >= 0` when present. If an approved ticket must always have a refund amount, add that conditional rule after confirming the business meaning of approved zero-value refunds.
- `order_id` should match `stg_orders.order_id`; use a relationship test and report unmatched tickets for review.
- Accepted `reason` and `status` values should be derived from a profile of the complete copied sheet. Visible examples are not enough to define the full list.

## `restuarant_commission_contracts` → `stg_restaurant_commission_contracts`

Source tab: `Sheet1`. The copied source filename contains the spelling `restuarant`; preserve that exact value in ingestion metadata. Use the corrected spelling `restaurant` in the canonical model name.

| Source field | Staging field | Initial type | Standardization and meaning |
| --- | --- | --- | --- |
| `contract_id` | `contract_id` | string | Trim; candidate primary key |
| `restaurant_id` | `restaurant_id` | string | Trim; candidate relationship to `stg_restaurants.restaurant_id` |
| `restaurant_name` | `restaurant_name` | string | Trim; compare with the restaurant dimension for mismatches |
| `commission_pct` | `commission_percent` | `DECIMAL(5,2)` | Parse as percentage points; do not divide by 100 until a consuming metric requires a fraction |
| `onboarding_fee` | `onboarding_fee` | `DECIMAL(12,2)` | Fixed-point amount; currency not stated |
| `effective_from` | `effective_from` | date | Parse as date |
| `effective_to` | `effective_to` | date | Parse as date |

Candidate checks:

- `contract_id`: `not_null`, `unique`.
- `restaurant_id`, `restaurant_name`, `commission_percent`, `effective_from`, `effective_to`: `not_null` unless source-owner confirmation says otherwise.
- `commission_percent` between 0 and 100 inclusive; `onboarding_fee >= 0` when present.
- `effective_from <= effective_to`.
- `restaurant_id` should match `stg_restaurants.restaurant_id`.
- Check that effective-date ranges do not overlap for the same restaurant. This is a custom test; define whether same-day boundary contact is allowed before implementing it.

## `marketing_campaigns_promos` → `stg_marketing_campaigns_promos`

Source tab: `Sheet1`. Source copy name: `Copy of marketing_campaigns_promos`.

| Source field | Staging field | Initial type | Standardization and meaning |
| --- | --- | --- | --- |
| `campaign_promo_id` | `campaign_promo_id` | string | Trim; candidate primary key |
| `campaign_name` | `campaign_name` | string | Trim; preserve display casing |
| `promo_code` | `promo_code` | string | Trim and uppercase for matching with `orders.promo_code` |
| `discount_type` | `discount_type` | string | Trim and lowercase; visible examples include `percentage` and `fixed_amount`; profile before enforcing accepted values |
| `discount_value` | `discount_value` | `DECIMAL(12,2)` | Fixed-point; interpret together with `discount_type` |
| `min_order_subtotal` | `min_order_subtotal` | `DECIMAL(12,2)` | Fixed-point threshold; currency not stated |
| `start_date` | `start_date` | date | Parse as date |
| `end_date` | `end_date` | date | Parse as date |
| `target_city` | `target_city` | string | Trim; preserve `ALL` as the all-cities sentinel; normalize city labels for joins |

Candidate checks:

- `campaign_promo_id`: `not_null`, `unique`.
- `campaign_name`, `promo_code`, `discount_type`, `start_date`, `end_date`: `not_null` unless source-owner confirmation says otherwise.
- `discount_value >= 0`; if type is `percentage`, `discount_value <= 100`.
- `min_order_subtotal >= 0`.
- `start_date <= end_date`.
- Check that non-`ALL` `target_city` values match the canonical city list after normalization.
- Do not require `promo_code` to be unique until we confirm whether codes can be reused across campaigns or validity windows.

## `courier_shifts_incentives` → `stg_courier_shifts_incentives`

Source tab: `Sheet1`. Source copy name: `Copy of courier_shifts_incentives`.

| Source field | Staging field | Initial type | Standardization and meaning |
| --- | --- | --- | --- |
| `shift_id` | `shift_id` | string | Trim; candidate primary key |
| `courier_id` | `courier_id` | string | Trim; candidate relationship to `stg_couriers.courier_id` |
| `city` | `city` | string | Trim and normalize for joining to the canonical city dimension |
| `vehicle_type` | `vehicle_type` | string | Trim and normalize case; profile values before enforcing a list |
| `shift_start_ts` | `shift_start_at` | timestamp | Parse consistently; source timezone is not stated |
| `shift_end_ts` | `shift_end_at` | timestamp | Parse consistently; source timezone is not stated |
| `base_hourly_rate` | `base_hourly_rate` | `DECIMAL(12,2)` | Fixed-point rate; currency not stated |
| `peak_bonus_per_order` | `peak_bonus_per_order` | `DECIMAL(12,2)` | Fixed-point amount per qualifying order; currency not stated |

Candidate checks:

- `shift_id`: `not_null`, `unique`.
- `courier_id`, `city`, `vehicle_type`, `shift_start_at`, `shift_end_at`: `not_null` unless source-owner confirmation says otherwise.
- `shift_start_at < shift_end_at`.
- `base_hourly_rate >= 0`; `peak_bonus_per_order >= 0`.
- `courier_id` should match `stg_couriers.courier_id`.
- Check `city` and `vehicle_type` against profiled, normalized value sets. Avoid rejecting new legitimate values based on a short sample.

## Implementation notes for dbt

Use dbt generic tests (`not_null`, `unique`, `relationships`, and `accepted_values` where the complete allowed set is known) in model YAML. Put conditional numeric/date rules and interval-overlap logic in named singular SQL tests. Keep each test name tied to the business rule so a failure is understandable to a teammate.

Before enabling strict accepted-value tests, profile the full sheets and review unexpected values. The first run should surface issues for review rather than silently dropping rows.

## `Orders` → `stg_orders` and `int_order_support_promo_context`

The local `orders.csv` seed is synthetic and follows the columns listed in the capstone README. `stg_orders` trims identifiers, uppercases promo codes, lowercases order status, parses money into fixed-point decimals, and parses event fields into timestamps. Optional lifecycle timestamps and `courier_id` remain nullable.

`stg_restaurants` also stages the city used to check promotion targeting. It trims restaurant fields, lowercases cuisine and city, parses coordinates and prep time as numeric values, and parses active/timestamps into typed columns.

`int_order_support_promo_context` retains one row per order and adds the count of linked support tickets and the sum of refund amounts present on those tickets. This amount is intentionally named `reported_refund_amount`: ticket status semantics have not been confirmed, so it is not represented as a paid refund or used to calculate net revenue. Missing values remain visible when tickets exist but every amount is null; no ticket is represented by zero.

Promotion lookup uses normalized promo code, the inclusive `start_date`/`end_date` window against `placed_at`, and either `target_city = 'ALL'` or a match to the normalized restaurant city. It reports `matched`, `unmatched`, `ambiguous`, `restaurant_city_missing`, or `no_promo_code`. If multiple campaigns match, campaign details remain null and the match count is retained.

The local checks reject negative order amounts and lifecycle timestamps that run backwards. The equation used by `total_amount` and the currency remain unconfirmed, so the model does not recalculate total or subtract reported refunds.

## `Order_Items` → `stg_order_items` and `int_order_item_summary`

The local `order_items.csv` seed is synthetic. `stg_order_items` preserves the item and order identifiers, trims names, lowercases the item category, parses quantity as an integer, parses prices as fixed-point decimals, and parses `created_at` as a timestamp. Each item must link to an existing staged order; quantity must be positive and prices/totals nonnegative.

`int_order_item_summary` groups item rows by order and exposes line count, total quantity, sum of source `line_total`, and sum of `quantity * unit_price`. These totals remain separate so differences can be inspected. We have not assumed `line_total` always equals quantity times unit price or that the sum equals the order subtotal.

## `Payments` → `stg_payments`

The local `payments.csv` seed is synthetic and includes a retry example. `stg_payments` keeps one row per payment ID and preserves the order ID, normalized method/status, fixed-point amount, uppercase currency, provider transaction reference, attempt number, and timestamps. Every payment attempt must link to a staged order; attempt number must be positive, amount nonnegative, and `updated_at` no earlier than `created_at`.

No payment status is yet treated as settled revenue. Before aggregating payment amounts, profile the real status values and confirm how retries, reversals, refunds, and provider references should affect the canonical paid amount. The synthetic rows use EUR only to make the example legible; this does not establish the real source currency.

## Questions to resolve before finalizing strict rules

1. What currency do these financial columns use? Are all trackers and Postgres amounts in EUR?
2. Are `created_at`, `shift_start_ts`, and `shift_end_ts` Lisbon local time or UTC, and do they include a timezone when exported through the Sheets API?
3. Can support tickets have no `order_id` or refund amount?
4. Can a restaurant have overlapping contracts during a transition or correction?
5. Are `discount_type` values limited to `percentage` and `fixed_amount`?
