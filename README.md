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
4.  Finding the percentage of total orders purchased by customers in a different state of residence from the seller.
### Payments, Freight, and Shipping Deadlines

5. Finding which payment method is predominantly used by customers along with the total orders, payment value, min, max, and percentage share of all payment.
6. Which order statuses have at least 25 orders containing an item whose freight cost is greater than its item price, and how many such orders fall into each status?
7.How many distinct orders had more than one payment record (payment_sequential > 1), and what is the average payment value across those split-payment records?
8. Which sellers have at least 15 order items whose shipping_limit_ts falls in the year 2018 (>= '2018-01-01'), and how many such items does each have?

### Sellers and Customer Reviews

9. Ranking the sellers based on their reviews (atleast 30)  from best to worst average review score
10.  Which orders involve more than one seller?
11.  Which five states have the highest number of sellers?
12. What percentage of customer reviews corresponds to each review score?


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



