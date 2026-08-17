# Data Dictionary

Seven linked tables covering the full transactional lifecycle: a customer places an
order, the order breaks into line items sourced from sellers, payment is recorded
against the order, and the customer may review it afterward.

![Schema](schema.svg)

## Row counts

| Table | Rows | Grain |
|---|---:|---|
| `customers` | 99,441 | one row per order-time customer record |
| `orders` | 99,441 | one row per order |
| `order_items` | 112,650 | one row per item within an order |
| `order_payments` | 103,886 | one row per payment instrument used on an order |
| `order_reviews` | 99,224 | one row per review |
| `products` | 32,951 | one row per product |
| `sellers` | 3,095 | one row per seller |
| `product_category_name_translation` | 71 | Portuguese → English category names |

## `customers`

| Column | Type | Notes |
|---|---|---|
| `customer_id` | varchar | **Key to `orders`.** Issued per order — *not* a stable person identifier |
| `customer_unique_id` | varchar | The durable person-level key. Use this to measure repeat purchase |
| `customer_zip_code_prefix` | int | First five digits of postcode |
| `customer_city` | varchar | |
| `customer_state` | varchar | Two-letter Brazilian state code |

> The `customer_id` / `customer_unique_id` split is the single most important
> subtlety in this schema. Any question about customer frequency, retention or
> lifetime value must aggregate on `customer_unique_id`; using `customer_id`
> returns exactly 1.0 orders per customer and silently answers nothing.

## `orders`

| Column | Type | Notes |
|---|---|---|
| `order_id` | varchar | Primary key |
| `customer_id` | varchar | FK → `customers` |
| `order_status` | varchar | `delivered`, `shipped`, `canceled`, `unavailable`, etc. |
| `order_purchase_timestamp` | datetime | When the order was placed |
| `order_approved_at` | datetime | Payment approval |
| `order_delivered_carrier_date` | datetime | Handover to carrier |
| `order_delivered_customer_date` | datetime | **Nullable** — empty for undelivered/cancelled orders |
| `order_estimated_delivery_date` | datetime | Promised date, for SLA comparison |

## `order_items`

| Column | Type | Notes |
|---|---|---|
| `order_id` | varchar | FK → `orders` |
| `order_item_id` | int | Sequence number within the order (1, 2, 3…) |
| `product_id` | varchar | FK → `products` |
| `seller_id` | varchar | FK → `sellers` |
| `shipping_limit_date` | datetime | Seller's shipping deadline |
| `price` | double | Item price, excluding freight |
| `freight_value` | double | Shipping cost apportioned to the item |

> Because an order can hold several items, joining `orders` to `order_items`
> multiplies order-level rows. Counting orders after that join requires
> `COUNT(DISTINCT order_id)`.

## `order_payments`

| Column | Type | Notes |
|---|---|---|
| `order_id` | varchar | FK → `orders` |
| `payment_sequential` | int | An order may be split across instruments |
| `payment_type` | varchar | `credit_card`, `boleto`, `voucher`, `debit_card`, `not_defined` |
| `payment_installments` | int | Number of instalments |
| `payment_value` | double | **Order-level** amount, not per item |

> `payment_value` is recorded per order. Joining out to `order_items` and summing
> it attributes the whole order value to each line, which overstates revenue for
> multi-item orders. Acceptable when comparing category *rank*; use
> `order_items.price` when absolute revenue accuracy matters.

## `order_reviews`

| Column | Type | Notes |
|---|---|---|
| `review_id` | varchar | Primary key |
| `order_id` | varchar | FK → `orders`. Reviews attach to the **order**, not the product |
| `review_score` | int | 1–5 |
| `review_comment_title` | varchar | Mostly empty |
| `review_comment_message` | varchar | Empty in 58,256 of 99,224 rows (58.7%) |
| `review_creation_date` | datetime | |
| `review_answer_timestamp` | datetime | |

## `products`

| Column | Type | Notes |
|---|---|---|
| `product_id` | varchar | Primary key |
| `product_category_name` | varchar | Portuguese. **NULL in 610 rows** |
| `product_name_lenght` | double | Spelling is as-is in the source data |
| `product_description_lenght` | double | |
| `product_photos_qty` | double | |
| `product_weight_g` | double | |
| `product_length_cm` / `product_height_cm` / `product_width_cm` | double | |

## `sellers`

| Column | Type | Notes |
|---|---|---|
| `seller_id` | varchar | Primary key |
| `seller_zip_code_prefix` | int | |
| `seller_city` | varchar | |
| `seller_state` | varchar | Two-letter state code |
