CREATE TABLE CUSTOMERS (
             customer_id TEXT PRIMARY KEY,
	         customer_unique_id TEXT NOT NULL,
			 city TEXT,
			 state_ TEXT
			 			 
);

CREATE TABLE ORDERS (
		order_id TEXT PRIMARY KEY,
		customer_id TEXT,
		order_status char(20),
		order_purchase_timestamp datetime
		order_delivered_customer_date  datetime,
		FOREIGN key (customer_id) REFERENCES CUSTOMERS(customer_id)
);

CREATE TABLE PRODUCT (
		product_id TEXT PRIMARY KEY,
		product_category_name TEXT
);

CREATE TABLE SELLERS (
		seller_id TEXT PRIMARY KEY,
		seller_city TEXT,
		seller_state TEXT
);


CREATE TABLE ORDER_ITEMS (
             order_id TEXT NOT NULL,
			 item_no INTEGER NOT NULL,
			 seller_id TEXT NOT NULL,
			 shipping_limit_ts TEXT,
			 price REAL NOT NULL,
			 freight_value REAL NOT NULL,
			 PRIMARY KEY(order_id, item_no),
			 FOREIGN KEY(order_id) REFERENCES ORDERS(order_id),
			 FOREIGN KEY(seller_id) REFERENCES SELLERS(seller_id)
);

CREATE TABLE PAYMENT (
    order_id TEXT NOT NULL,
    payment_sequential INTEGER NOT NULL,
    paymet_type TEXT,
    payment_installments CHAR(2),
    payment_value NUMERIC(3,2),
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES ORDERS(order_id)
);

CREATE TABLE REVIEWS (
		review_id TEXT PRIMARY KEY,
		order_id TEXT,
		review_score INTEGER,
		review_comment_message TEXT,
		FOREIGN KEY (order_id) REFERENCES ORDERS(order_id)
);

INSERT OR IGNORE INTO CUSTOMERS
SELECT customer_id, customer_unique_id,
       customer_city, customer_state
FROM olist_customers_dataset;

INSERT INTO ORDERS
SELECT order_id, customer_id, order_status,
       order_purchase_timestamp
FROM olist_orders_dataset;

INSERT INTO PAYMENT (
    order_id,
    payment_sequential,
    paymet_type,
    payment_installments,
    payment_value
)
SELECT order_id,
       payment_sequential,
       payment_type,
       payment_installments,
       payment_value
FROM olist_order_payments_dataset;

INSERT INTO PRODUCT
SELECT product_id, product_category_name
FROM olist_products_dataset;

INSERT OR IGNORE INTO REVIEWS
SELECT review_id, order_id,
       review_score, review_comment_message
FROM olist_order_reviews_dataset;

INSERT INTO SELLERS
SELECT seller_id, seller_city, seller_state
FROM olist_sellers_dataset;

INSERT INTO ORDER_ITEMS
SELECT order_id, order_item_id, seller_id, shipping_limit_date, price, freight_value
FROM olist_order_items_dataset;

DROP TABLE olist_customers_dataset;
DROP TABLE olist_order_items_dataset;
DROP TABLE olist_order_payments_dataset;
DROP TABLE olist_order_reviews_dataset;
DROP TABLE olist_orders_dataset;
DROP TABLE olist_products_dataset;
DROP TABLE olist_sellers_dataset;

--Question 1
SELECT order_id, customer_id, order_purchase_timestamp
FROM ORDERS
WHERE order_status = 'shipped'
AND order_purchase_timestamp >= '2018-01-01'
AND order_purchase_timestamp < '2018-02-01'
ORDER BY order_purchase_timestamp;

--Question 2
SELECT state_ AS state
FROM CUSTOMERS
WHERE state_ IS NOT NULL
EXCEPT
SELECT seller_state
FROM SELLERS
WHERE seller_state IS NOT NULL
ORDER BY state;

-- Question 3
SELECT UPPER(city) AS city, state_ AS state
FROM CUSTOMERS
UNION
SELECT UPPER(seller_city) AS city, seller_state AS state
FROM SELLERS
ORDER BY state, city;

--Question 4. Finding the percentage of total orders purchased by customers in a different state of residence from the seller.
SELECT total_orders, cross_orders, round(100 * cross_orders / total_orders,2) as pct_cross_state
FROM(
			SELECT  
				(SELECT count(DISTINCT order_id) FROM ORDER_ITEMS) as total_orders,
				(SELECT count(DISTINCT oi.order_id)
				  FROM CUSTOMERS c, ORDERS o, ORDER_ITEMS oi, SELLERS s

				  WHERE o.customer_id = c.customer_id
					  AND  o.order_id = oi.order_id
					  AND oi.seller_id = s.seller_id
					  AND c.state_ <> s.seller_state) as cross_orders
);

--Question 5. Finding which payment method is predominantly used by customers along with the total orders, payment value, min, max, and percentage share of all payment. 
SELECT paymet_type as Payment_method, 
				 count(*) as Payments,
				 count(DISTINCT order_id) as total_orders,
				 round(	sum(	payment_value),2) as total_paid,
				 round(	avg(	payment_value),2) as avg_paid,
				 min(	payment_value) as min_payment,
				 max(payment_value) as max_payment,
				 round(100 * sum(payment_value) / (SELECT sum(payment_value)	FROM PAYMENT), 2) as pct_of_total
FROM PAYMENT
GROUP by paymet_type
HAVING count(*) >= 100
ORDER by total_paid desc;


--Question 6. Which order statuses have at least 25 orders containing an item whose freight cost is greater than its item price, and how many such orders fall into each status?
SELECT order_status,
       COUNT(DISTINCT order_id) AS high_freight_orders
FROM ORDERS
WHERE order_status IS NOT NULL
  AND order_id IN (
      SELECT order_id
      FROM ORDER_ITEMS
      WHERE freight_value > price
  )
GROUP BY order_status
HAVING COUNT(DISTINCT order_id) >= 25
ORDER BY high_freight_orders DESC;


--Question 7. How many distinct orders had more than one payment record (payment_sequential > 1), and what is the average payment value across those split-payment records?

SELECT COUNT(DISTINCT order_id) AS split_payment_orders,
       ROUND(AVG(payment_value), 2) AS avg_split_payment_value
FROM PAYMENT
WHERE payment_sequential > 1
  AND order_id IN (
      SELECT order_id
      FROM ORDERS
  );

--Question 8. Which sellers have at least 15 order items whose shipping_limit_ts falls in the year 2018 (>= '2018-01-01'), and how many such items does each have?

SELECT seller_id,
       COUNT(*) AS items_2018_limit
FROM ORDER_ITEMS
WHERE shipping_limit_ts >= '2018-01-01'
  AND order_id IN (
      SELECT order_id
      FROM ORDERS
      WHERE order_status IS NOT NULL
  )
GROUP BY seller_id
HAVING COUNT(*) >= 15
ORDER BY items_2018_limit DESC;



--Question 9. Ranking the sellers based on their reviews (atleast 30)  from best to worst average review score
SELECT s.seller_id, s.seller_state, s.seller_city, count(*) as reviewed_orders,  round(	avg(r.review_score),2) as avg_score
FROM SELLERS s
JOIN (SELECT DISTINCT order_id, seller_id FROM ORDER_ITEMS) os
			on os.seller_id = s.seller_id
JOIN REVIEWS r
			on r.order_id = os.order_id
GROUP BY s.seller_id
HAVING COUNT(*) >= 30
ORDER BY avg_score DESC, reviewed_orders DESC;
--Question 10. Which orders involve more than one seller?

SELECT order_id,
       COUNT(DISTINCT seller_id) AS total_sellers
FROM ORDER_ITEMS
GROUP BY order_id
HAVING COUNT(DISTINCT seller_id) > 1
ORDER BY total_sellers DESC;


--Question 11. Which five states have the highest number of sellers?

SELECT seller_state,
       COUNT(*) AS total_sellers
FROM SELLERS
GROUP BY seller_state
ORDER BY total_sellers DESC
LIMIT 5;


--Question 12. What percentage of customer reviews corresponds to each review score?

SELECT review_score,
       COUNT(*) AS total_reviews,
       ROUND(100.0 * COUNT(*) /
       (SELECT COUNT(*) FROM REVIEWS), 2) AS percentage
FROM REVIEWS
GROUP BY review_score
ORDER BY review_score;
