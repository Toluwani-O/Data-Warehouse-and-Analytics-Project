# 📚 Data Catalog – Gold Layer

## 📌 Overview

The **Gold Layer** represents the business-level data model of the data warehouse. It is designed to support analytical reporting, business intelligence, and data-driven decision-making.

The Gold Layer consists of **dimension tables** and **fact tables**, organized according to business entities and transactional activities.

### Gold Layer Tables

| Table Name | Table Type | Description |
|---|---|---|
| `gold.dim_customers` | Dimension | Stores customer demographic and geographic information. |
| `gold.dim_products` | Dimension | Stores product details and classification attributes. |
| `gold.fact_sales` | Fact | Stores transactional sales data for analytical purposes. |

---

## 1. 👥 gold.dim_customers

**Purpose:** Stores customer information enriched with demographic and geographic attributes to support customer analysis and reporting.

### Columns

| Column Name | Data Type | Description |
|---|---|---|
| `customer_key` | INT | Surrogate key uniquely identifying each customer record in the dimension table. |
| `customer_id` | INT | Unique numerical identifier assigned to each customer. |
| `customer_number` | NVARCHAR(50) | Alphanumeric identifier representing the customer, used for tracking and referencing. |
| `first_name` | NVARCHAR(50) | Customer's first name, as recorded in the system. |
| `last_name` | NVARCHAR(50) | Customer's last name or family name. |
| `country` | NVARCHAR(50) | Country of residence for the customer (e.g., Australia). |
| `marital_status` | NVARCHAR(50) | Customer's marital status (e.g., Married, Single). |
| `gender` | NVARCHAR(50) | Customer's gender (e.g., Male, Female, n/a). |
| `birthdate` | DATE | Customer's date of birth, stored in YYYY-MM-DD format (e.g., 1971-10-06). |
| `create_date` | DATE | Date and time when the customer record was created in the source system. |

---

## 2. 📦 gold.dim_products

**Purpose:** Provides detailed product information, including product identifiers, names, categories, costs, and other product attributes. It supports product analysis and reporting.

### Columns

| Column Name | Data Type | Description |
|---|---|---|
| `product_key` | INT | Surrogate key uniquely identifying each product record in the product dimension table. |
| `product_id` | INT | Unique identifier assigned to the product for internal tracking and referencing. |
| `product_number` | NVARCHAR(50) | Structured alphanumeric code representing the product, often used for categorization or inventory management. |
| `product_name` | NVARCHAR(50) | Descriptive product name, including key details such as type, color, and size. |
| `category_id` | NVARCHAR(50) | Unique identifier for the product's category, linking it to its high-level classification. |
| `category` | NVARCHAR(50) | Broader classification of the product (e.g., Bikes, Components), used to group related products. |
| `subcategory` | NVARCHAR(50) | More detailed classification of the product within its category, such as product type. |
| `maintenance_required` | NVARCHAR(50) | Indicates whether the product requires maintenance (e.g., Yes, No). |
| `cost` | INT | Cost or base price of the product, measured in monetary units. |
| `product_line` | NVARCHAR(50) | Specific product line or series to which the product belongs (e.g., Road, Mountain). |
| `start_date` | DATE | Date when the product became available for sale or use. |

---

## 3. 💰 gold.fact_sales

**Purpose:** Stores transactional sales data, capturing order details, customer and product references, sales amounts, quantities, and pricing information. It serves as the central fact table for sales analysis and business reporting.

### Columns

| Column Name | Data Type | Description |
|---|---|---|
| `order_number` | NVARCHAR(50) | Unique alphanumeric identifier for each sales order (e.g., SO54496). |
| `product_key` | INT | Surrogate key linking the sales record to the product dimension table. |
| `customer_key` | INT | Surrogate key linking the sales record to the customer dimension table. |
| `order_date` | DATE | Date when the order was placed. |
| `shipping_date` | DATE | Date when the order was shipped to the customer. |
| `due_date` | DATE | Date when the order payment was due. |
| `sales_amount` | INT | Total monetary value of the sale for the line item, measured in whole currency units (e.g., 25). |
| `quantity` | INT | Number of product units ordered for the line item (e.g., 1). |
| `price` | INT | Price per unit of the product for the line item, measured in whole currency units (e.g., 25). |

---

## 4. 🔗 Data Model Relationships

The Gold Layer follows a dimensional modeling approach, consisting of two dimension tables and one fact table.

The `gold.fact_sales` table connects to the dimension tables through surrogate keys.

### Relationships

```sql
gold.fact_sales.customer_key
    → gold.dim_customers.customer_key

gold.fact_sales.product_key
    → gold.dim_products.product_key
```

### [Data Model Structure](https://drive.google.com/file/d/1McxiKjMbQvzicHNWZ2X7B4S2FweHArdJ/view?usp=sharing)

```text
             gold.dim_customers
                     |
                     | customer_key
                     |
                     ▼
               gold.fact_sales
                     ▲
                     |
                     | product_key
                     |
              gold.dim_products
```

---

## 5. 📊 Data Model Summary

| Table | Table Type | Description |
|---|---|---|
| `gold.dim_customers` | Dimension | Contains customer demographic and geographic attributes. |
| `gold.dim_products` | Dimension | Contains product details and classification attributes. |
| `gold.fact_sales` | Fact | Contains transactional sales measures and references to customer and product dimensions. |

---

## 6. 🎯 Purpose of the Gold Layer

The Gold Layer provides a business-ready data model that supports:

- Customer analysis and segmentation.
- Product performance analysis.
- Sales trend analysis.
- Revenue and quantity reporting.
- Business intelligence dashboards.
- Data-driven decision-making.

---

**Documentation:** Gold Layer Data Catalog  
**Database:** SQL Data Warehouse  
**Modeling Approach:** Dimensional Modeling  
**Tables Documented:** 3 (2 Dimension Tables, 1 Fact Table)
