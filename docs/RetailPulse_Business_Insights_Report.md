# RetailPulse – Executive Business Insights & Profitability Strategy Report

**Dataset Scope:** Cleaned Superstore Star Schema (`9,993` deduplicated order lines, `5,009` orders, `793` unique customers, `2014-01-03` to `2017-12-30`).
**Overall Performance:** **\$2,296,919.49** Total Sales | **\$286,409.08** Net Profit | **12.47%** Profit Margin | **\$458.56** Average Order Value (AOV).

---

## 1. Which products generate the highest revenue?
- **Top Category:** **Technology** leads revenue and profit, anchored by high-margin Copiers and high-volume Phones.
- **Top Sub-Categories by Revenue:**
  1. **Phones (Technology):** **\$330,007.05** sales | **\$44,515.73** profit (`13.49%` margin)
  2. **Chairs (Furniture):** **\$328,167.73** sales | **\$26,602.23** profit (`8.11%` margin)
  3. **Storage (Office Supplies):** **\$223,843.61** sales | **\$21,278.83** profit (`9.51%` margin)
  4. **Tables (Furniture):** **\$206,965.53** sales | **-\$17,725.48** loss (`-8.56%` margin)
  5. **Binders (Office Supplies):** **\$203,412.73** sales | **\$30,221.76** profit (`14.86%` margin)
- **Top Individual Products by Revenue:**
  1. *Canon imageCLASS 2200 Advanced Copier*: **\$61,599.82** sales | **\$25,199.93** profit (`40.91%` margin) — #1 in both revenue and profit.
  2. *Fellowes PB500 Electric Punch Plastic Comb Binding Machine*: **\$27,453.38** sales | **\$7,753.04** profit (`28.24%` margin).
  3. *Cisco TelePresence System EX90 Videoconferencing Unit*: **\$22,638.48** sales | **-\$1,811.08** loss (`-8.00%` margin due to `50%` discount).

> **Key Takeaway:** High revenue does not guarantee profit. **Tables** (#4 revenue) and **Cisco EX90** (#3 product revenue) are net loss-makers due to aggressive discounting.

---

## 2. Which regions perform best and worst?
| Region | Orders | Sales | Net Profit | Profit Margin % | Avg Discount % |
|---|---:|---:|---:|---:|---:|
| **West** (Best Overall) | 1,611 | \$725,457.82 | **\$108,418.45** | **14.94%** | 10.93% |
| **East** | 1,401 | \$678,499.87 | \$91,534.84 | 13.49% | 14.53% |
| **South** (Lowest Sales) | 822 | \$391,721.91 | \$46,749.43 | 11.93% | 14.73% |
| **Central** (Lowest Profit & Margin) | 1,175 | \$501,239.89 | **\$39,706.36** | **7.92%** | **24.04%** |

- **Top Performing States:** **California** (**+\$76,381.39**, `16.69%` margin) and **New York** (**+\$74,038.55**, `23.82%` margin) together generate **52.5%** of total company profit.
- **Worst Performing States:** **Texas** (**-\$25,729.36**, `37.02%` avg discount), **Ohio** (**-\$16,959.32**, `32.50%` avg discount), **Pennsylvania** (**-\$15,559.96**, `32.86%` avg discount), and **Illinois** (**-\$12,607.89**, `39.00%` avg discount).

---

## 3. What are the monthly and yearly sales trends?
| Year | Orders | Sales | YoY Sales Growth | Net Profit | YoY Profit Growth | Profit Margin % |
|---:|---:|---:|---:|---:|---:|---:|
| **2014** | 969 | \$483,966.13 | &mdash; | \$49,556.03 | &mdash; | 10.24% |
| **2015** | 1,038 | \$470,532.51 | -2.78% | \$61,618.60 | +24.34% | 13.10% |
| **2016** | 1,315 | \$609,205.60 | **+29.47%** | \$81,795.17 | **+32.74%** | 13.43% |
| **2017** | 1,687 | \$733,215.26 | **+20.36%** | \$93,439.27 | +14.24% | 12.74% |

- **Seasonality:** Every year exhibits a pronounced **H2/Q4 surge** (September, November, December), peaking in **November 2017 (\$118,447.82)**, while **January–February** are consistently the slowest months (e.g., February 2017: \$20,301.13).

---

## 4. Which customer segments contribute the most profit?
| Segment | Customers | Orders | Sales | Net Profit | Profit Margin % | Profit / Customer |
|---|---:|---:|---:|---:|---:|---:|
| **Consumer** | 409 | 2,586 | \$1,161,401.34 | **\$134,119.21** | 11.55% | \$327.92 |
| **Corporate** | 236 | 1,514 | \$706,146.37 | \$91,979.13 | 13.03% | \$389.74 |
| **Home Office** | 148 | 909 | \$429,371.78 | \$60,310.74 | **14.05%** | **\$407.50** |

- **Retention & RFM Tiers:** Out of `793` customers, `781` (**98.49%**) are repeat buyers averaging `6.32` orders each. **89 VIP Champions** (`11.2%` of customers) generate **\$136,771.32** in profit (`47.8%` of total company net profit), while **155 At-Risk / Unprofitable** accounts (`19.5%`) generate **-\$71,212.43** in net losses.

---

## 5. Why are certain products generating losses?
1. **The 20% Discount Cliff:**
   - `0%` Discount (`4,798` lines): **+\$320,987.60** profit (**29.51%** margin, `0` loss lines).
   - `1–10%` Discount (`94` lines): **+\$9,029.18** profit (**16.61%** margin).
   - `11–20%` Discount (`3,709` lines): **+\$91,756.30** profit (**11.58%** margin).
   - `21–30%` Discount (`226` lines): **-\$10,357.22** loss (**-10.06%** margin).
   - `31–50%` Discount (`310` lines): **-\$48,447.73** loss (**-24.80%** margin).
   - `>50%` Discount (`856` lines): **-\$76,559.05** loss (**-119.20%** margin, `100%` of lines lose money).
2. **Loss-Making Sub-Categories:**
   - **Tables** (`-\$17,725.48`, `26.13%` avg discount; `203` of `319` lines unprofitable)
   - **Bookcases** (`-\$3,472.56`, `21.11%` avg discount)
   - **Supplies** (`-\$1,189.10`, driven by high-cost electric letter openers)
3. **High-Ticket Machine Markdowns:** *Cubify CubeX 3D Printers* (Double & Triple Head) and *Lexmark MX611dhe* were discounted `40–53%`, generating `-\$17,309.93` in combined losses across just `31` units.

---

## 6. Actionable Business Strategies to Improve Profitability
1. **Enforce a Hard 20% Discount Guardrail (Approval Workflow Above 20%):**
   - Capping line-item discounts at `20%` (holding cost and unit volume constant) increases net profit from **\$286,409.08** to **\$505,559.88** — a **+\$219,150.80 (+76.5%) profit recovery opportunity**.
2. **Restructure Pricing & Freight in Central Region & Key Loss States (TX, OH, PA, IL):**
   - Eliminate blanket `30–80%` binder/appliance/furniture promos in Texas (`37%` avg discount) and Illinois (`39%` avg discount); replace with tiered volume rebates (`10–15%` max) tied to basket size.
3. **Reprice or Bundle Loss-Making Furniture (`Tables` & `Bookcases`):**
   - Require minimum order thresholds or bundle `Tables` with high-margin `Chairs` / `Accessories` (`25.05%` margin) and `Paper` (`43.39%` margin), and discontinue or renegotiate vendor cost on *Cubify CubeX 3D Printers*.
4. **Expand High-Margin `Home Office` & `Copiers` Growth Programs:**
   - `Home Office` yields the highest profit per customer (**\$407.50**) and margin (`14.05%`); target B2B/remote-work bundles pairing `Copiers` (`37.20%` margin) and `Accessories` (`25.05%` margin).
5. **Q4 Inventory & Margin Protection:**
   - Pre-position inventory ahead of September–December demand peaks and restrict deep clearance markdowns during November (`8.18%` margin in Nov 2017 vs `25.06%` in Mar 2017).
