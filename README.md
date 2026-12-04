# E-COMMERCE PERFORMANCE, CUSTOMER RETENTION & OPERATIONAL ANALYSIS

# TABLE OF CONTENT
i. Table of Content
ii. Tool and Technologies
1. Project Overview
2. Business Overview
3. Data Preparation and Cleaning
4. SQL Analysis
5. Power BI Dashboard
6. Key Insights
7. Data Limitations and Considerations
8. Conclusions

# TOOL AND TECHNOLOGIES
The tools and technologies used include:
1. PostgreSQL - Used for cleaning, transforming, validating, and analyzing the data
2. SQL - Used for employing joins, CTEs, aggregations, analytical queries and functions
3. DB Browser(SQLite) - Used to open the raw database file and extract the tables as CSV formats
4. pgAdmin4 - Used to run the postgreSQL
5. Power BI - Used for the data modelling, DAX measures, visualizing the analyzed date, and building the interactive dashboards
6. DAX - The formula language in power BI used to calculate the KPIs, performance metrics, and retention measures

# PROJECT OVERVIEW
This project explores the performance of an e-commerce business operating across multiple African regions. It examines transaction activity, customer purchasing behavior, product returns, refund records, and customer support events to identify operational patterns, areas that may require attention, and help make business informed decisions. The project involved preparing and validating a large database using DB Browser (SQLite) to extract the tables into my preferred work environment which is pgAdmin where I used PostgreSQL to perform SQL based analysis and later used Power BI to develop an interactive 4-page dashboard. Rather than focusing on sales and profit figures, the analysis connects transaction performance with customer retention, returns and refunds, and operational activity.

# BUSINESS OBJECTIVES
The objectives were to:
1. To evaluate the performance of transactions made by customers and completion trend over time
2. To understand the repeat purchase behavior across acquisition cohorts and the retention rate of customers
3. To investigate and identify refund patterns and analyze the returned orders
4. To examine the different customer support events across operational hubs
5. To identify the performance signals and translate analytical findings into easy to understand and practical recommendations the business can use to make decisions

# DATA PREPARATION AND CLEANING
The data preparations and cleaning were carried out in postgreSQL before the analytical tables were used in Power BI to visualize the data. The original database contained 3 tables which were the orders table, products table, and the customers table. In course of the cleaning several other tables were created and a regional dataset containing 3  datasets was connected to the database as this helped to answer the business objectives and to analyze the data across the different African countries the e-commerce operated
1. Orders Data-table:
It contained approximately 2.03 million order records, identified the exact duplicates in the records and order IDs. Removed the exact duplicate rows while preserving a conflict order-ID collision for further investigation while creating flags for the duplicate order IDs, invalid quantities, and missing delivery information. The order timestamps were standardized for time-based analysis and retained the negative quantities as flagged records than removing them. This resulted in the order records becoming exactly 2 million records.
2. Customer Data-table:
Identified duplicate customer IDs, conflicting customer records, reviewed missing customer attributes, and created a cleaned customer table using a row-numbering approach to select the earliest signup/purchase record for each customer IDs. Flagged the duplicate customer IDs instead of treating every duplicate as an identical record and this resulted the customers data records to go from 180,000 to 179,932.
3. Refund Data:
Combined refund records from three regional datasets, standardized the refund fields and reason categories. The missing currency information were recovered by matching the refund records to their corresponding orders, validated refund references and refund amounts. This led to creating a unified refund dataset table for subsequent analysis and it contained 323,828 records.
4. Customer Support Events:
This support dataset contained 250,000 unique events, it was in a JSONL format and it was imported into PostgreSQL using JSONB. The structured fields such as event ID, order ID, event type, hub, payment method and escalation level were extracted. Used the extracted fields to create an enriched support-event view by joining support events to order information. Records with missing customer-region information were retained by assigning them an 'Unknown Region-category'.
The Products data-table was cleaned and did not require further investigations, although tests were carried out on it to determine this.

# SQL ANALYSIS
SQL was used to investigate the business performance and prepare the data for dashboard development. The key areas of analysis included; transaction performance by currency; monthly completed order trends; completed and returned order distribution; return rates across transaction currencies; refund reconciliation and refund amounts; customer acquisition cohorts and purchases repeated; support event distribution by category and hub; relationships between support-event categories and returned orders. Several techniques such as CTEs, window functions, aggregate functions, conditional aggregation, JOINS, and others.

# POWER BI DASHBOARD
This consists of four analytical pages namely:
1. BUSINESS OVERVIEW: It provides a high level view of transaction performance and it showed that the completed transactions increased to a peak of 253,382 in August 2026 before declining to 113,426 in October 2026. This decline represents an important performance signal that requires further investigation.
  <img width="669" height="374" alt="Screenshot 2026-12-04 121749" src="https://github.com/user-attachments/assets/7ab0270e-eef6-43f0-8c47-9807f724331b" />

2. Customer Retention: Examined the repeat-purchase behavior of customers using customer-cohort analysis. It showed that Month 1 retention varied across the cohorts(November 2025 recorder 20.80% while in July 2026 it was 73.89%) which suggested differences in early repeat purchasing although newer cohorts had shorter observation periods.
  <img width="672" height="378" alt="Screenshot 2026-12-04 121812" src="https://github.com/user-attachments/assets/116f8176-610c-4c11-936a-74063e11f435" />

3. Refunds & Returns: Investigated returned orders, refund amounts and refund reasons. The overall return rate was 16.19% and all returned orders had a corresponding refund record. 323,828 returned orders were identified and the refund amounts were validated against returned-order values by currency. There was an 100% refund coverage for all refund IDS and this indicates that the refund-record matches completely but doesn't independently establish refund settlement.
  <img width="668" height="376" alt="Screenshot 2026-12-04 121833" src="https://github.com/user-attachments/assets/91fa2c56-bf10-42cd-9db4-35b9f1742a24" />

4. Operational Insights: This combines the performance of transactions with the support activity of customers. Five event categories were recorded and each of the category accounted for approximately one-fifth of the total event records. About 3,005 support events had missing customer-region information and were stored under an 'Unknown Region' field.
  <img width="669" height="375" alt="Screenshot 2026-12-04 121856" src="https://github.com/user-attachments/assets/bbeb0424-412f-4ddd-9b83-1348986041e9" />

The complete interactive Power BI dashboard can be accessed below
[Download the Power BI dashboard (.pbix)]
(https://drive.google.com/drive/folders/1vH7U6E959MbYuZnQ6fqTZO1g5_tIwp7g)

# KEY INSIGHTS
The analysis carried out highlighted several area that needed the attention of the management.
1. Declining transaction activity: The transactions completed declined by 55.2% between August 2026 and October 2026. 
Recommendation: investigate changes in marketing activity, demands of customer, availability of products, fulfillment capacity, and reporting completeness.
2. Differences in customer repeating purchase: In month 1 retention varied across customer cohorts.
Recommendation: consider targeted post-purchase engagement while monitoring subsequent cohorts. Acquisition channels, payment methods, and customer regions with lower early repeat purchasing should be looked at.
3. Returns and refunds monitoring: The return rate was 16.19%, while the refund coverage record was a 100%.
Recommendation: High-volume refund reasons and product categories should be investigated to identify potential opportunities to reduce avoidable returns. The existing refund reconciliation controls should still be maintained.
4. Customer support operations: The support events were distributed relatively evenly across the 5 recorded categories.
Recommendations: Event patterns by hub and category should be strictly monitored and the event counts be complemented with service-level, response-time, and resolution metrics

# DATA LIMITATIONS AND CONSIDERATIONS
1. November 2026 represents an incomplete observation period
2. Monetary values were retained in their original currencies and no foreign exchange conversion were applied before-hand
3. The refund record coverage does not measure refund processing speed, settlement success or the customer's receipt
4. Cohort retention measures monthly repeat purchasing, not continuous retention
5. The missing customer-region values were retained as "Unknown Region"
6. Support- event associations are descriptive and should not be determined as casual relationships

 # CONCLUSION
 This project shows how SQL and Power BI can be used together to transform large, fragmented datasets into actionable business insights. The analysis provides a broader view of e-commerce operations and highlight areas where further investigation and improvement may be needed.

 # AUTHOR: Judah Anuulopo
 Professional Focus: Data Analytics|Data Management|Business Intelligence
 

