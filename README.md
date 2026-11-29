# Data-Management-Final-Project-KEDGEBS
## Project team

Batuhan Uzunlar, Anbuchelvan MANIVANNAN, Ali Esmaeil Zadeh, and Likit Poojari SUNDARA.

Project Scenerio: An operations analyst uses the Olist database to understand where the marketplace operates, how customers pay, which orders involve multiple sellers, and how customers rate their orders.

# Exploring Olist Orders and Marketplace Geography with SQL

We developed this project for the Data Management course at KEDGE Business School. Using SQLite and the Brazilian E-Commerce Public Dataset by Olist, we built a relational database and explored where customers and sellers are located across Brazil.


### Database design and data loading

We created new tables that include necessary columns.

- **Primary keys.** Each order is identified by `order_id`. In `ORDER_ITEMS`, we used `(order_id, item_no)` as a composite primary key because one order can contain several items.
- **Foreign keys.** `ORDERS.customer_id` links each order to a customer. In `ORDER_ITEMS`, `order_id` and `seller_id` identify the order and seller associated with each item.
- **Required fields.** We used `NOT NULL` for fields such as `price` and `freight_value` so that each order item has both amounts recorded.
- **Data loading.** We used `INSERT INTO ... SELECT` to copy selected columns from the imported Olist tables. For `CUSTOMERS` and `REVIEWS`, we used `INSERT OR IGNORE` so that a repeated primary key would be skipped and the remaining rows could still be loaded.


## Analysis


## Business Questions

### Order Activity and Marketplace Geography

1. Which orders were purchased in January 2018 and have the status `shipped`?
2. Which states have customers but no sellers in the dataset?
3. Which city–state pairs appear in the customer records, the seller records, or both?
4. Among orders with at least one item, how many and what percentage involve at least one seller located in a different state from the customer?

### Payments, Freight, and Shipping Deadlines

5. Among payment methods with at least 100 payment records, how many payments and distinct orders does each method account for? What are its total, average, minimum, and maximum payment amounts, and its share of total payment value?
6. Which order statuses have at least 25 orders in which the freight charge exceeds the item price for at least one item, and how many such orders does each status have?
7. How many orders have a second or later payment record, and what is the average value of those additional payments?
8. Among orders with a recorded status, which sellers have at least 15 items with a shipping deadline on or after January 1, 2018, and how many qualifying items does each seller have?

### Sellers and Customer Reviews

9. Among sellers associated with at least 30 order reviews, which have the highest average review scores, and where are they located?
10. Which orders contain items from more than one seller, and how many distinct sellers are involved in each order?
11. Which five states have the most registered sellers, and how many sellers are registered in each?
12. How many customer reviews have each review score, and what percentage of all reviews does each score represent?


## Database structure

| Table | What it stores |
| --- | --- |
| `CUSTOMERS` | Customer IDs, unique customer identifiers, cities, and states |
| `ORDERS` | Order IDs, customer references, order status, and purchase timestamps |
| `ORDER_ITEMS` | Items within each order, their sellers, shipping deadlines, prices, and freight charges |
| `SELLERS` | Seller IDs, cities, and states |
| `PAYMENT` | Payment methods, installment counts, and payment amounts by order |
| `REVIEWS` | Review scores and comments linked to orders |
| `PRODUCT` | Product IDs and category names |

`ORDER_ITEMS` uses `(order_id, item_no)` as its primary key, so each order can contain multiple numbered items. The current schema stores the product catalog separately. Linking an item to its product category would require adding `product_id` to `ORDER_ITEMS`.



