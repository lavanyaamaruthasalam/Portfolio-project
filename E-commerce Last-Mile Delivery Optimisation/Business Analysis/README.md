# Business Analysis & Solution Design — E-Commerce Last-Mile Delivery Optimisation

This Business Analysis case study translates empirical SQL and Power BI fulfillment findings across **96,476+ delivered orders** into a structured **Dual-Funnel Order Routing & SLA Optimization Framework**.

Rather than replacing core order management systems, warehouse physical infrastructure, or checkout platforms, the proposed solution introduces a post-approval **Geography Assessment** decision point that routes orders into differentiated **Same-State** and **Cross-State** fulfillment pathways with route-calibrated delivery promises.

The Business Analysis deliverables focus on answering key operational questions such as:

- What operational gaps in the current AS-IS fulfillment process drive extended delivery cycle times and severe regional disparities?
- Which root causes are empirically proven by historical order data versus operational hypotheses requiring field validation?
- Where should a post-approval geography and corridor routing decision point be introduced without disrupting existing checkout or warehouse systems?
- How should carrier allocation, regional hub handoffs, and customer delivery promises differ between Same-State and Cross-State orders?
- What functional capabilities (`FR-01` – `FR-08`) are required to operationalize route-specific routing and SLA governance?


## Business Analysis Approach

The Business Analysis work followed a structured end-to-end progression from empirical diagnosis to solution specification:

**Current-State (AS-IS) Process Mapping**
→ **Bottleneck & SLA Calibration Diagnosis**
→ **7-Branch Fishbone Root-Cause Analysis**
→ **AS-IS vs. TO-BE Gap Identification**
→ **TO-BE Dual-Funnel Process Design**
→ **Functional Requirements Specification (FR-01 – FR-08)**
→ **Scope & Success Measurement Definition**


## Key Business Solution

The proposed **Dual-Funnel Order Routing & SLA Optimization Framework** introduces:

- Automated post-approval geography and distance-band assessment (`FR-01`)
- Differentiated **Same-State** (`114.98 hrs` baseline) and **Cross-State** (`283.73 hrs` baseline) fulfillment classification (`FR-02`, `FR-03`)
- Route-specific carrier selection and regional hub/line-haul prioritization (`FR-04`, `FR-05`, `FR-06`)
- Route-calibrated customer delivery promises replacing static, over-buffered estimates (`FR-07`)
- End-to-end milestone tracking and stakeholder SLA visibility (`FR-08`)


## Key Business Analysis Deliverables

### 1. Project Overview Document

Documents the business problem, objectives, stakeholder matrix, business triggers, explicit In-Scope and Out-of-Scope boundaries, analytical progression (`Levels 1–4`), assumptions, evidence required, AS-IS vs. TO-BE process, and key business improvements.

[Open Project Overview](Project%20Overview.docx)


### 2. End-to-End Case Study Presentation

13-slide visual case study covering the AS-IS fulfillment journey (`12.56 days` total; `74.32%` last mile), regional disparity (`5.6×` gap between `SP` at `4.74 days` and `RR` at `26.38 days`), delivery promise calibration audit (`91.9%` early vs. `8.1%` late), 7-branch Fishbone RCA, Same-State (`35,123` orders) vs. Cross-State (`62,210` orders) comparative proof, AS-IS vs. TO-BE gap analysis, Dual-Funnel TO-BE routing diagram, and Functional Requirements (`FR-01` – `FR-08`).

[Open Final Case Study Deck](Ecommerce_Order_Delivery_Carousel.pdf)


## Scope of the Solution

### In Scope

- AS-IS fulfillment process decomposition and bottleneck diagnosis (`Purchase → Approval → Carrier → Customer`)
- 7-branch Fishbone Root-Cause Analysis separating data-verified drivers from operational hypotheses
- AS-IS vs. TO-BE Gap Analysis across routing, carrier allocation, delivery promises, and exception visibility
- Dual-Funnel TO-BE workflow design (`Same-State Funnel` vs. `Cross-State Funnel`)
- Functional Requirements specification (`FR-01` – `FR-08`) and KPI measurement framework

### Out of Scope

- Replacing core order management systems, warehouse physical hardware, or payment platforms
- Building predictive machine learning ETA models or dynamic pricing algorithms
- Renegotiating third-party carrier commercial rate cards or interstate tax regulations


## How Success Is Measured

The proposed framework defines operational and customer-experience measures across five areas:

- **Last-Mile Transit Efficiency** — Average Carrier-to-Customer Transit Time (Hours / Days) by Corridor
- **Regional Equity** — Cross-State vs. Same-State Delivery Duration Ratio (compressing the `5.6×` extreme gap)
- **Delivery Promise Accuracy** — Route-Calibrated ETA Accuracy Rate (reducing artificial early estimate buffers while holding late deliveries `< 5%`)
- **Seller & Carrier Handoff Discipline** — Milestone SLA Compliance Rate across approval, dispatch, and regional hub handoffs
- **Data Integrity** — Out-of-Sequence Timestamp Quarantine Rate (`0%` negative intervals in operational reporting)
