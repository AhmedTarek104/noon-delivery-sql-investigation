# Does Late Delivery Cost Us Repeat Customers?
## A SQL-Driven Product Investigation

*Framed as a Noon-style MENA marketplace analysis using the Olist Brazilian E-Commerce dataset as a structural analog.*

---

### The Question

For any marketplace-style platform — whether Noon in the UAE or Olist in Brazil — delivery is the moment where the promise becomes real. A customer who orders confidently and receives late has no UI to redeem that trust: the box arrives wrong, and a review or a silent churn follows. The question I set out to answer is specific: **does a late first delivery measurably reduce the probability that a customer returns?** If yes, how large is that gap, and which parts of the catalog and logistics network are driving it most?

---

### Stage 1: How Big Is the Problem?

Across **98,470 delivered orders**, **7,826 were late** — an overall late rate of **~7.95%**. That headline masks significant volatility: the platform held a steady 3–5% late rate through most of 2017, then spiked sharply in November 2017 (14.3%), February 2018 (16.0%), and peaked at **21.4% in March 2018** — meaning roughly 1 in 5 deliveries that month missed the promised date. This isn't a rounding error in SLA compliance; it's a recurring operational failure that customers experience in volume.

---

### Stage 2: Does It Actually Hurt Satisfaction?

Yes, dramatically. Joining all delivered orders to their review scores:

| Delivery Status | Orders with Review | Avg Score | 1-Star % | 5-Star % |
|---|---|---|---|---|
| **Late** | 7,700 | **2.57** | **46.2%** | 22.2% |
| On-Time | 88,653 | **4.29** | 6.6% | 62.4% |

Late delivery doesn't just nudge scores down — it inverts the distribution entirely. A customer who receives their order on time leaves a 5-star review 62% of the time. A customer who receives it late leaves a **1-star review 46% of the time**. The average score gap is 1.73 points on a 5-point scale. At scale, late deliveries are the platform's single largest driver of negative reviews and the reputational damage that follows.

---

### Stage 3: Does It Actually Hurt Retention?

This is the key finding.

| First-Order Status | Customers | Returned | Repeat Rate |
|---|---|---|---|
| **Late** | 7,604 | 191 | **2.51%** |
| On-Time | 85,746 | 2,610 | **3.04%** |

Customers whose first order arrived late return at a rate of **2.51%**, compared to **3.04%** for customers whose first order arrived on time. That is a **17.4% lower repeat rate** for late-first-order customers.

To put this concretely: of 7,604 customers who experienced a late first delivery, **7,413 never came back**. Only 191 returned. Every one of those 7,413 non-returning customers represents a lifetime value that the platform will never recoup — and a significant fraction of the churn is directly attributable to that first bad delivery experience.

One important nuance: the dataset's overall repeat purchase rate is low across the board (~3%), which reflects this platform's single-purchase-dominated behavior (most Brazilian e-commerce customers at the time transacted once). Even so, the gap between 2.51% and 3.04% is real and statistically meaningful at this sample size — and in a high-LTV marketplace like Noon, where customers buy electronics, fashion, and groceries across categories, that gap translates to substantially more lost revenue per churned customer.

*Note: Olist's overall repeat-purchase rate is low (~3%) because 
the dataset captures a limited time window rather than full 
platform lifetime behavior. The relative gap between late and 
on-time customers — not the absolute rate — is the meaningful 
signal here.*
---

### Stage 4: Where should we focus first?

The naive read of the data — "São Paulo has the most late 
orders" — would lead to the wrong action. São Paulo accounts 
for 6,697 late deliveries, but it also accounts for 78,598 of 
all orders (roughly 80% of total platform volume). Its late 
rate is 8.52%, only marginally above the 7.95% platform 
average. São Paulo isn't underperforming — it's just where 
most of the business happens.

The more useful question is: which categories and states are 
late at a rate meaningfully above average, regardless of size?

By absolute volume, the categories contributing the most late 
orders are bed_bath_table (920), health_beauty (857), and 
furniture_decor (688) — these matter because of scale, and 
fixing logistics for these categories would move the platform-
wide number the most.

By rate, MA stands out at 23.6% late — nearly 3x the platform 
average — though on a small base (95 orders). This isn't yet 
a priority by volume, but it's worth flagging as an early 
warning sign: if MA's order volume grows while that rate 
holds, it becomes a much bigger problem later.

**Recommendation:** Prioritize the three high-volume categories 
for immediate logistics review (biggest GMV impact per fix), 
while setting an automated rate-monitoring alert on smaller, 
high-rate states like MA so problems are caught before they 
scale — rather than chasing the state with the most late 
orders in raw count.

### Stage 5: What's the Size of the Opportunity?

Of the 7,604 customers whose first order was late, **7,412 never placed a second order**. Their first-order payment value sums to:

| Metric | Value |
|---|---|
| Churned late customers (no repeat) | 7,412 |
| Revenue at risk from delay-driven churn | **R$1,289,060** |
| Total platform GMV | R$16,008,900 |
| Revenue at risk as % of GMV | **8.05%** |

This is a conservative estimate — it captures only the first-order value of churned customers, not the LTV they would have generated across future orders. The true opportunity cost is larger.

---

### My Recommendation

The data points to a clear, actionable priority: **focus delivery SLA improvement on São Paulo-based sellers in the bed_bath_table, health_beauty, and furniture_decor categories first.** These three categories together represent over 2,400 late deliveries sourced predominantly from SP, and they sit in product verticals where repeat purchase behavior is high (home goods and personal care are habitual buys). A 20% reduction in late delivery rate across just these three categories would recover approximately 500 customer journeys — and at even modest LTV assumptions, that is significant incremental revenue. Concretely: implement seller-level delivery SLA scorecards with escalation thresholds, prioritize same-day fulfillment SLA audits for SP warehouse partners, and consider building customer-facing proactive delay notifications (messaging has been shown to recover ~30-40% of satisfaction loss when delays are communicated before the expected date passes).

---

### Methodology Note

This analysis uses the **Olist Brazilian E-Commerce Public Dataset** (available on Kaggle), which contains 99,441 orders placed between September 2016 and August 2018 on the Olist marketplace in Brazil. All SQL queries were written and validated locally against a SQLite database, with BigQuery-compatible versions prepared for production use. The dataset is used as a **structural analog** for a Noon-style MENA marketplace investigation: the underlying dynamics of delivery SLA, customer satisfaction, and first-order churn are marketplace-agnostic, even though the specific geography, currency (BRL), and seller ecosystem differ from a UAE or KSA context. Key limitations: (1) repeat purchase rates in this dataset are atypically low, reflecting a specific phase of Brazilian e-commerce adoption — a MENA analog would likely show higher baseline retention and therefore a larger absolute gap; (2) the churn attribution assumes correlation, not proven causation — a controlled experiment (randomized delivery windows) would be needed to fully isolate delay as the causal variable.
