# App Store Performance Dashboard

A data analytics portfolio project analyzing 1.2M+ Apple App Store applications to identify pricing strategies and engagement drivers that inform SaaS growth decisions.

## Project Overview

This project uses SQL aggregations and window functions to analyze 1,230,376 app records from the Apple App Store (collected October 2021, covering apps from 2008-2021). The goal is to uncover patterns in monetization, user ratings, and category performance to guide product positioning and pricing strategies for SaaS growth.

## Business Problem & Objectives

- **Optimize app store pricing and engagement strategies** to inform SaaS growth
- Identify which **price points and categories** drive the highest revenue potential
- Understand **engagement metrics** that correlate with app success
- Determine which **genres show the strongest monetization opportunity** for paid apps

## Data Description

The SQL output files in `data/` contain aggregated metrics from 1.23M+ Apple App Store applications:

| File | Description |
|------|-------------|
| `01_dataset_snapshot.csv` | Overview: 1.23M apps, 26 genres, 509K developers |
| `03_price_tier_distribution.csv` | Pricing breakdown by tier |
| `04_free_vs_paid.csv` | Free vs Paid comparison |
| `11_genre_scorecard.csv` | Genre-level KPIs |
| `14_yoy_releases_by_genre.csv` | Temporal trends (2013-2021) |
| `06_top15_paid_by_reviews.csv` | Top performing paid apps |
| `12_top3_per_genre.csv` | Top 3 apps per genre |

**Note:** The raw dataset is not included due to size. The Tableau workbook connects to pre-aggregated SQL output files.

## SQL Analysis Summary

This analysis employed advanced SQL techniques:

- **Aggregations & GROUP BY** — Genre-level KPIs (avg rating, review counts, paid/free split)
- **Window Functions** — RANK() for top apps per genre; NTILE() for engagement quartiles
- **CASE Statements** — Price tier creation, app age buckets
- **Date Functions** — Year extraction for temporal trending

### Key Transformations
- Created price tiers: Free, $0.01-$0.99, $1.00-$2.99, $3.00-$9.99, $10.00+
- Generated engagement quartiles per genre using NTILE(4)
- Computed free vs. paid performance metrics

## Tableau Dashboard

### Main Views & KPIs

| View | Type | Key Metrics |
|------|------|-------------|
| Executive Summary | KPI Tiles | Total Apps: 1.23M, Genres: 26, Developers: 509K |
| Genre Performance | Horizontal Bar | Avg Reviews by Genre |
| Price Tier Mix | Pie Chart | App Distribution by Price |
| Free vs Paid | Side-by-side Bar | Rating & Review Comparison |
| YoY Trend | Line Chart | App Releases Over Time |

### Dashboard Screenshot

![Dashboard Overview](images/dashboard_overview.png)

### How to Interact

1. **Filters**: Use Primary_Genre to drill down by category
2. **Tooltips**: Hover over charts for detailed metrics
3. **Sheets**: Click sheet tabs to explore specific views

### Key Insights

- **91.6% of apps are free** — monetization is driven by in-app purchases, not upfront pricing
- **Weather and Games** genres have the highest average ratings (2.59, 2.55)
- **Photo & Video** and **Music** lead in engagement (22M+ max reviews)
- **Paid apps** receive 10x fewer reviews on average (91 vs 893) but maintain similar ratings
- **Productivity and Business** (SaaS-focused genres) show lower ratings but high update frequency

## How to Reproduce

### Prerequisites
- Tableau Desktop 2021+ or Tableau Public
- (Optional) SQLite3 to re-run queries

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/YOUR_USERNAME/app-store-performance-dashboard.git
   ```

2. **Open Tableau**
   - Launch Tableau Desktop or open Tableau Public
   - Open `tableau/Appstore Performance.twbx`

3. **Connect Data** (if prompted)
   - The workbook connects to CSV files in `data/`
   - Ensure all CSV files are present

4. **Explore**
   - Use filters (Primary_Genre, Price Tier) to drill down
   - Hover over charts for tooltips

### Software Versions
- Tableau 2021+
- (Optional) Python 3.9+ with pandas (to re-run SQL queries)

## Portfolio Highlights

- **"Queried and analyzed 1.2M+ product records using advanced SQL joins, window functions, and aggregations to identify pricing and engagement drivers across app categories."**

- **"Built an interactive Tableau dashboard visualizing monetization KPIs and performance trends to inform SaaS growth strategy for executive stakeholders."**

## Future Improvements

- Add geographic analysis if location data becomes available
- Incorporate revenue estimation based on pricing and download proxies
- Create user cohort analysis for retention insights

## Repository Structure

```
app-store-performance-dashboard/
├── data/                    # Aggregated SQL outputs (Tableau-ready)
│   ├── 01_dataset_snapshot.csv
│   ├── 03_price_tier_distribution.csv
│   ├── 04_free_vs_paid.csv
│   ├── 11_genre_scorecard.csv
│   ├── 14_yoy_releases_by_genre.csv
│   └── ...
├── sql/
│   └── app_store_analysis.sql    # Full SQL analysis
├── images/
│   └── dashboard_overview.png    # Dashboard screenshot
├── tableau/
│   └── Appstore Performance.twbx # Tableau workbook
├── README.md
├── LICENSE
└── .gitignore
```

## License

MIT License - see [LICENSE](LICENSE) for details.

---

## Connect

If you have questions or want to discuss this project, feel free to open an issue or reach out!
