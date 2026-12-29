This end-to-end Data Analysis and Business Analysis case study explores how an existing e-commerce order fulfillment workflow can be optimized to reduce overall delivery cycle times, address severe regional transit disparities, and align customer-facing delivery promises with actual route performance.

The proposed **Dual-Funnel Order Routing & SLA Optimization Framework** introduces a post-approval geography assessment and route-differentiated fulfillment pathways (**Same-State** vs. **Cross-State**) without replacing core order management systems, warehouse infrastructure, or checkout platforms.

The case study focuses on answering key business and analytical questions such as:

- Which operational stage accounts for the largest share of end-to-end order delivery time?
- Are delivery delays driven by product category characteristics or geographic and network routing structure?
- How do customer destination states, seller concentration, and origin-destination corridors impact last-mile transit time?
- Why do cross-state shipments experience higher transit durations than same-state shipments even within comparable distance bands?
- How accurately do customer-facing estimated delivery dates reflect actual fulfillment performance?
- What functional capabilities and routing workflows are required to optimize same-state and cross-state delivery execution?


## Business & Data Analysis Approach

The project followed a structured end-to-end Data Analysis to Business Analysis progression:

**Data Quality & Timestamp Audit**
→ **Stage-Level Bottleneck Analysis**
→ **Category & Geography Isolation**
→ **Haversine Distance & Corridor Analysis**
→ **SLA Promise Calibration Audit**
→ **Fishbone Root-Cause Analysis**
→ **AS-IS vs. TO-BE Gap Analysis**
→ **TO-BE Dual-Funnel Process Design**
→ **Functional Requirements (FR-01 – FR-08)**


## Project Overview

In the existing process, approved orders move through a uniform fulfillment and carrier handoff workflow regardless of origin-destination state alignment or transit distance, while customer delivery promises rely on static, over-buffered estimates.

Empirical analysis across **96,476+ delivered orders** revealed that **Carrier → Customer (Last Mile)** consumes **9.33 days (`74.32%`)** of the **12.56-day** total delivery cycle, with **SP → RR** deliveries taking **5.6× longer** (`26.38 days`) than **SP → SP** deliveries (`4.74 days`), while **91.9% (`88,649` orders)** arrived ahead of conservative delivery estimates.

The analysis identified a clear opportunity to split post-approval fulfillment into differentiated **Same-State** (`114.98 hrs` baseline) and **Cross-State** (`283.73 hrs` baseline) routing funnels paired with route-calibrated delivery promises.


## Key Business Solution

The proposed **Dual-Funnel Order Routing & SLA Optimization Framework** introduces:

- Automated post-approval geography and distance-band assessment
- Differentiated **Same-State** vs. **Cross-State** fulfillment routing pathways
- Geography-based carrier allocation and regional hub prioritization
- Route-calibrated customer delivery promises replacing static estimate buffers
- Proactive seller handoff (`48-hour` SLA) and in-transit milestone exception alerts
- Upstream ETL timestamp validation to quarantine out-of-sequence logging anomalies

The framework optimizes routing logic and SLA governance within the existing order lifecycle rather than replacing core ERP or warehouse platforms.


## Key Project Deliverables

### 1. Project Overview

Documents the business problem, objectives, stakeholder matrix, triggers, explicit In-Scope and Out-of-Scope boundaries, analytical progression (`Levels 1–4`), assumptions, evidence required, AS-IS vs. TO-BE process, and key business improvements.

[Open Project Overview](Business%20Analysis/Project%20Overview.docx)


### 2. SQL Bottleneck & Corridor Analysis

Executes data quality checks, negative timestamp anomaly audits (`1,359` Approval → Carrier; `23` Carrier → Customer), single-category attribution filtering (`99.2%`), origin-destination corridor matrices, and Haversine distance-band comparisons across **Same-State** (`35,123` records) and **Cross-State** (`62,210` records) shipments.

[Open SQL Analysis Script](SQL/Order_Delivery_Performance_Analysis.sql)


### 3. Interactive Power BI SLA & Geography Dashboard

3-page executive dashboard covering **Operational Overview & Stage Bottleneck**, **Category & Customer Geography Performance**, and **Geography Impact on Last-Mile Delivery & SLA Compliance**.

[Open Power BI Dashboard](Power%20BI/Ecommerce_Order_Delivery_Performance.pbix)


### 4. End-to-End Case Study Presentation

13-slide visual case study covering the business problem, stage bottleneck diagnosis, regional disparity (`5.6×` gap), delivery promise audit (`91.9%` early vs. `8.1%` late), 7-branch Fishbone RCA, AS-IS vs. TO-BE gap analysis, Dual-Funnel TO-BE routing architecture, and Functional Requirements (`FR-01` – `FR-08`).

[Open Final Case Study Deck](Business%20Analysis/Ecommerce_Order_Delivery_Carousel.pdf)


## Scope of the Solution

### In Scope

- End-to-end fulfillment stage duration decomposition (`Purchase → Approval → Carrier → Customer`)
- Timestamp integrity auditing and negative duration exclusion rules
- Product category sensitivity verification (`97,879` single-category orders)
- Seller concentration, origin-destination state pair, and Haversine distance-band analysis
- Same-State vs. Cross-State transit latency comparison and SLA promise compliance benchmarking
- 7-branch Fishbone Root-Cause Analysis and AS-IS vs. TO-BE Gap Analysis
- Dual-Funnel TO-BE routing workflow and Functional Requirements (`FR-01` – `FR-08`)

### Out of Scope

- Replacing core order management systems, warehouse physical hardware, or payment platforms
- Downstream payment and review tables (`order_payments`, `order_reviews`) outside physical fulfillment diagnosis
- Multi-category order duration attribution (`787` orders / `0.8%`) and noisy 3-way `Category × Seller × Customer` splits
- Developing predictive machine learning ETA models or dynamic pricing algorithms
- Renegotiating third-party carrier commercial contracts or interstate tax policies


## How Success Is Measured

The proposed framework defines operational and customer-experience measures across five areas:

- **Last-Mile Transit Efficiency** — Average Carrier-to-Customer Transit Time (Hours / Days) by Corridor
- **Regional Equity** — Cross-State vs. Same-State Delivery Duration Ratio (reducing the `5.6×` extreme gap)
- **Seller Dispatch Discipline** — Seller Handoff SLA Compliance Rate (`≤ 48 hours` post-approval)
- **Delivery Promise Accuracy** — Route-Calibrated ETA Accuracy Rate (reducing artificial early buffer while keeping late deliveries `< 5%`)
- **Data Integrity** — Out-of-Sequence Timestamp Quarantine Rate (`0%` negative durations in operational reporting)


## Repository Navigation

- [`SQL/`](./SQL) — Complete documented SQL script and query methodology
- [`Power BI/`](./Power%20BI) — `.pbix` dashboard file and exported visual screenshots
- [`Business Analysis/`](./Business%20Analysis) — `Project Overview.docx` and `Ecommerce_Order_Delivery_Carousel.pdf`
