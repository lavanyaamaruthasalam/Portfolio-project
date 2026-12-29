# Power BI Dashboard — E-Commerce Last-Mile Delivery & SLA Performance

This interactive 3-page Power BI report translates SQL fulfillment and geographic transit findings into an executive decision-support dashboard for operations, logistics, seller management, and customer experience teams.

The dashboard highlights where delays accumulate across the order lifecycle, demonstrates why product category is not the root cause, quantifies the `5.6×` regional transit disparity from São Paulo (`SP`) hubs, and audits customer-facing delivery promise accuracy across **96,476 delivered orders**.

The dashboard focuses on answering key operational questions such as:

- Where is the primary bottleneck across the end-to-end fulfillment timeline?
- Are high-volume product categories experiencing disproportionate last-mile delays?
- How sharply does last-mile transit time escalate across macro-regions and destination states?
- How much buffer exists between customer-facing estimated delivery dates and actual delivery dates?


## Dashboard Analytical Flow

The report guides stakeholders from macro KPIs down to root-cause geographic levers:

**Page 1: Operational Overview & Stage Bottleneck**
→ **Page 2: Category & Customer Geography Performance**
→ **Page 3: Geography Impact on Last-Mile Delivery & SLA Compliance**


## Key Power BI Deliverables

### 1. Interactive Power BI Report (`.pbix`)

Contains the relational data model, DAX measures, stage duration calculations, regional groupings, and 3-page interactive report layout.

[Open Power BI Dashboard](Ecommerce_Order_Delivery_Performance.pbix)


### 2. Page 1 — Operational Overview & Stage Bottleneck

Displays headline KPIs (`96K` Total Orders Analyzed, `12.56` Average Delivery Days, `74.32%` Carrier-to-Customer Share, `-11.18` Estimated vs. Actual Buffer Days) alongside the stage duration bar chart and **AS-IS Order Delivery Process Flow** (`10.42 hrs` → `68.62 hrs` → `224.01 hrs`).

![Operational Overview & Stage Bottleneck](01_Operational_Overview.png)


### 3. Page 2 — Category & Customer Geography Performance

Contrasts order volume against average last-mile hours across top high-volume categories (`bed_bath_table` through `auto`, showing consistent ~`200–250 hr` bars) paired with macro-regional transit performance (`North / Northeast > 400 hrs` vs. `Central West ~285 hrs` vs. `South / Southeast ~195 hrs`).

![Category & Customer Geography Performance](02_Category_Geography_Performance.png)


### 4. Page 3 — Geography Impact on Last-Mile Delivery & SLA Compliance

Isolates `SP` seller origin to compare destination state transit times (`SP → SP` at `113.86 hrs` vs. `SP → RR` at `633.04 hrs`) alongside the **Estimated vs. Actual Delivery** breakdown (`88,649` / `91.9%` Before Estimate vs. `7,827` / `8.1%` After Estimate).

![Geography Impact on Last-Mile Delivery](03_Geography_Impact_SLA.png)


## Scope of the Dashboard

### In Scope

- End-to-end stage duration KPIs and AS-IS process flow visualization (`Purchase → Approval → Carrier → Customer`)
- High-volume product category volume vs. last-mile delay comparison
- Macro-regional and destination-state transit benchmarking (`SP` seller origin deep dive)
- Customer delivery promise accuracy (`Before Estimate` vs. `After Estimate`) and buffer quantification

### Out of Scope

- Real-time live carrier API tracking feeds
- Financial freight cost or carrier rate-card profitability modeling
- Post-delivery customer review sentiment dashboards


## Key Metrics & Visual Takeaways

- **Last-Mile Share (`74.32%`):** `224.01 hours` out of `303.05 total hours` (`12.56 days`) occurs after carrier handoff.
- **Regional Extremes (`5.6×` Gap):** `SP → SP` orders arrive in **113.86 hours (`4.74 days`)**, while `SP → RR` orders take **633.04 hours (`26.38 days`)**.
- **Conservative Promise Buffer (`-11.18 Days`):** **91.9% (`88,649` orders)** arrive ahead of estimated delivery dates while **8.1% (`7,827` orders)** arrive late, confirming inflated static delivery estimates.
