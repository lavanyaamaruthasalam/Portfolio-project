# SQL Analysis — E-Commerce Last-Mile Delivery & Fulfillment Bottleneck

This SQL analysis investigates end-to-end order fulfillment cycle times across **99,441 e-commerce orders** (Brazilian E-Commerce Public Dataset / Olist) to pinpoint where delivery delays occur, separate product category effects from geographic routing friction, and benchmark actual delivery performance against customer-facing SLA estimates.

Executed in **SQLite**, the script enforces strict timestamp hygiene, single-category attribution rules, and indirect zip-code prefix geolocation joins to ensure accurate operational metrics.

The SQL analysis focuses on answering key questions such as:

- Which fulfillment stage (`Purchase → Approval`, `Approval → Carrier`, or `Carrier → Customer`) drives the largest share of total delivery time?
- How many out-of-sequence (negative) timestamp records exist across lifecycle stages, and how should they be quarantined?
- Do last-mile transit times vary significantly across high-volume product categories?
- How do seller concentration (`SP`, `MG`, `PR`) and origin-destination state pairs affect last-mile delivery duration?
- Do cross-state shipments experience higher transit times than same-state shipments within identical Haversine distance bands?
- Does multi-seller or multi-item order complexity explain `Approval → Carrier` handoff delays?


## SQL Analytical Progression

The SQL pipeline followed a structured, multi-level diagnostic workflow:

**Sanity & Integrity Checks**
→ **Negative Timestamp Audit**
→ **Level 1: Stage Bottleneck Decomposition**
→ **Level 2: Single-Category Sensitivity**
→ **Level 3: Seller & Customer Corridor Matrix**
→ **Level 4: Haversine Distance & Same-State vs. Cross-State**
→ **Seller & Item Complexity Check**


## Data Hygiene & Modeling Rules

- **Timestamp Anomaly Quarantine:** Audited all stage transitions and excluded out-of-sequence records (`0` in `Purchase → Approval`; `1,359` / `1.37%` in `Approval → Carrier`; `23` / `0.02%` in `Carrier → Customer`) from stage-average calculations while preserving them in raw audit queries.
- **Single-Category Attribution (`99.2%`):** Isolated `97,879` single-category orders for category-level duration analysis while excluding `787` multi-category orders (`0.8%`) to avoid arbitrary duration attribution across mixed baskets.
- **Indirect Geolocation Bridge:** Deduplicated `1,000,163` geolocation rows into `19,015` unique zip-code prefixes (`AVG(lat)`, `AVG(lng)`) before joining via `customer_zip_code_prefix` and `seller_zip_code_prefix` to compute Haversine distances without many-to-many row duplication.


## Key SQL Deliverables

### 1. Complete SQL Diagnostic Script

Contains all sanity checks, null audits, timestamp anomaly queries, stage duration calculations, category sensitivity checks, corridor matrices, and Haversine distance-band queries.

[Open SQL Analysis Script](Order_Delivery_Performance_Analysis.sql)


## Scope of the SQL Analysis

### In Scope

- Table row counts, primary-key grain checks, null audits, and orphan record detection (`775` itemless orders isolated)
- Negative timestamp duration detection and exclusion rules
- End-to-end fulfillment stage duration breakdown (`Hours`, `Days`, and `% Share`)
- Single-category last-mile transit comparison across top volume categories
- Origin-destination state corridor analysis (`SP → SP` vs. `SP → RR`) and Haversine distance-band modeling (`0–100 km` to `1,000+ km`)
- Same-State vs. Cross-State transit latency comparison within distance tiers

### Out of Scope

- Downstream payment and review tables (`order_payments`, `order_reviews`)
- Noisy 3-way `Category × Seller State × Customer State` cross-tabulations with low cell sample sizes
- Predictive machine learning transit-time modeling


## Key Analytical Findings Validated in SQL

- **Primary Bottleneck (`74.32%`):** **Carrier → Customer (Last Mile)** averages **224.01 hours (`9.33 days`)** out of a **12.56-day (`303.05 hours`)** total fulfillment journey, followed by **Approval → Carrier (`68.62 hours`)** and **Purchase → Approval (`10.42 hours`)**.
- **Category Independence:** Major categories show tightly clustered last-mile durations (`226.72–238.68 hours`), confirming delays are geographic rather than SKU-driven.
- **Extreme Corridor Disparity (`5.6×`):** With `70.8%` of sellers concentrated in `SP`, last-mile transit escalates from **113.86 hours (`4.74 days`) for `SP → SP`** to **633.04 hours (`26.38 days`) for `SP → RR`**.
- **Cross-State Network Friction:** **Cross-State shipments (`62,210` records, `283.73 hours` avg)** remain systematically slower than **Same-State shipments (`35,123` records, `114.98 hours` avg)** even within identical distance bands.
