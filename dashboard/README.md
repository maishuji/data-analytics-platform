# Sales dashboard

Part 4 of the capstone: three charts of the 2020 SoftCart sales, built by hand in
Looker Studio (now called Data Studio). The report is private, so this page keeps the
chart definitions and the totals needed to rebuild and check it.

## Getting Started

Download the data from the repository root (68,003 sales):

```sh
mkdir -p data/dashboard
curl -fL -o data/dashboard/ecommerce.csv https://cf-courses-data.s3.us.cloud-object-storage.appdomain.cloud/IBM-DB0321EN-SkillsNetwork/analytics/ecommerce.csv
```

In a blank report, add the file with the "CSV File Upload" connector. `price`, `day`,
`month`, `quarter` and `year` must be Numbers; `category` and `item` must be Text.

## Charts

| Chart | Dimension | Metric | Sort | Filter |
|---|---|---|---|---|
| Line: total sales by month, 2020 | `month` | Sum of `price` | `month`, ascending | None |
| Pie: total sales by category | `category` | Sum of `price` | `price`, descending | None |
| Column: mobile phone sales by quarter, 2020 | `quarter` | Sum of `price` | `quarter`, ascending | Include `item` equal to `Mobile` |

A second page lists 10 rows. Looker Studio groups identical rows, so that table counts
44,838 rows instead of 68,003. The chart totals include every sale.

## Checking the totals

```sh
f=data/dashboard/ecommerce.csv
awk -F, 'NR > 1 { t[$2] += $7 } END { for (k in t) print k, t[k] }' "$f" | sort -n
awk -F, 'NR > 1 { t[$5] += $7 } END { for (k in t) print k, t[k] }' "$f" | sort
awk -F, 'NR > 1 && $6 == "Mobile" { t[$3] += $7 } END { for (k in t) print k, t[k] }' "$f" | sort -n
```

| Month | Total sales | Month | Total sales |
|---|---:|---|---:|
| 1 | 2,143,579 | 7 | 1,975,697 |
| 2 | 1,673,807 | 8 | 1,961,923 |
| 3 | 1,988,763 | 9 | 1,931,054 |
| 4 | 1,866,881 | 10 | 1,974,957 |
| 5 | 1,937,700 | 11 | 1,950,553 |
| 6 | 1,992,023 | 12 | 1,926,732 |

| Category | Total sales | Share |
|---|---:|---:|
| Electronics | 22,456,250 | 96.3% |
| Ebooks | 594,863 | 2.6% |
| Music | 272,556 | 1.2% |

| Quarter | Mobile phone sales |
|---|---:|
| 1 | 1,905,903 |
| 2 | 1,953,107 |
| 3 | 1,865,315 |
| 4 | 1,837,005 |

Shares are rounded, so they add up to 100.1%.
