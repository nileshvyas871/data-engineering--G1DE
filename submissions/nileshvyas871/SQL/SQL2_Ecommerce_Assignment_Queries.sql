
-- Student: Nilesh Vyas
-- Assignment: E-commerce Order Management
-- Database: PostgreSQL

-- Q1. Customers with no orders

SELECT
    c.customer_id,
    c.customer_name,
    c.email,
    c.city
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.customer_id
)
ORDER BY c.customer_id;


-- Q2. Orders per customer

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY
    total_orders DESC,
    c.customer_id;


-- Q3. Revenue by product

SELECT
    p.product_id,
    p.product_name,
    COALESCE(
        SUM(oi.quantity * oi.unit_price)
            FILTER (WHERE o.order_id IS NOT NULL),
        0
    ) AS total_revenue
FROM products AS p
LEFT JOIN order_items AS oi
    ON oi.product_id = p.product_id
LEFT JOIN orders AS o
    ON o.order_id = oi.order_id
    AND o.order_status = 'delivered'
GROUP BY
    p.product_id,
    p.product_name
ORDER BY
    total_revenue DESC,
    p.product_id;


-- Q4. Top 3 customers by spending

SELECT
    c.customer_id,
    c.customer_name,
    SUM(oi.quantity * oi.unit_price) AS total_spending
FROM customers AS c
INNER JOIN orders AS o
    ON o.customer_id = c.customer_id
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY
    total_spending DESC,
    c.customer_id
LIMIT 3;


-- Q5. Products never ordered

SELECT
    p.product_id,
    p.product_name,
    p.category_id,
    p.list_price
FROM products AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items AS oi
    WHERE oi.product_id = p.product_id
)
ORDER BY p.product_id;


-- Q6. Highest-revenue product per category

WITH product_revenue AS (
    SELECT
        cat.category_id,
        cat.category_name,
        p.product_id,
        p.product_name,
        COALESCE(
            SUM(oi.quantity * oi.unit_price)
                FILTER (WHERE o.order_id IS NOT NULL),
            0
        ) AS total_revenue
    FROM categories AS cat
    INNER JOIN products AS p
        ON p.category_id = cat.category_id
    LEFT JOIN order_items AS oi
        ON oi.product_id = p.product_id
    LEFT JOIN orders AS o
        ON o.order_id = oi.order_id
        AND o.order_status = 'delivered'
    GROUP BY
        cat.category_id,
        cat.category_name,
        p.product_id,
        p.product_name
),
ranked_products AS (
    SELECT
        category_id,
        category_name,
        product_id,
        product_name,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY category_id
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_revenue
)
SELECT
    category_id,
    category_name,
    product_id,
    product_name,
    total_revenue
FROM ranked_products
WHERE revenue_rank = 1
ORDER BY category_id, product_id;


-- Q7. Customers with above-average spending

WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(oi.quantity * oi.unit_price) AS total_spending
    FROM customers AS c
    INNER JOIN orders AS o
        ON o.customer_id = c.customer_id
    INNER JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY
        c.customer_id,
        c.customer_name
),
average_spending AS (
    SELECT
        AVG(total_spending) AS average_customer_spending
    FROM customer_spending
)
SELECT
    cs.customer_id,
    cs.customer_name,
    cs.total_spending,
    av.average_customer_spending
FROM customer_spending AS cs
CROSS JOIN average_spending AS av
WHERE cs.total_spending > av.average_customer_spending
ORDER BY
    cs.total_spending DESC,
    cs.customer_id;


-- Q8. Most recent order per customer

WITH customer_orders AS (
    SELECT
        c.customer_id,
        c.customer_name,
        o.order_id,
        o.order_date,
        o.order_status,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_id
            ORDER BY
                o.order_date DESC NULLS LAST,
                o.order_id DESC NULLS LAST
        ) AS order_number
    FROM customers AS c
    LEFT JOIN orders AS o
        ON o.customer_id = c.customer_id
)
SELECT
    customer_id,
    customer_name,
    order_id,
    order_date,
    order_status
FROM customer_orders
WHERE order_number = 1
ORDER BY customer_id;


-- Q9. Customers who purchased from every category

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT p.category_id) AS categories_purchased
FROM customers AS c
INNER JOIN orders AS o
    ON o.customer_id = c.customer_id
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
WHERE o.order_status = 'delivered'
GROUP BY
    c.customer_id,
    c.customer_name
HAVING COUNT(DISTINCT p.category_id) = (
    SELECT COUNT(*)
    FROM categories
)
ORDER BY c.customer_id;


-- Q10. Second-highest revenue product per category

WITH product_revenue AS (
    SELECT
        cat.category_id,
        cat.category_name,
        p.product_id,
        p.product_name,
        COALESCE(
            SUM(oi.quantity * oi.unit_price)
                FILTER (WHERE o.order_id IS NOT NULL),
            0
        ) AS total_revenue
    FROM categories AS cat
    INNER JOIN products AS p
        ON p.category_id = cat.category_id
    LEFT JOIN order_items AS oi
        ON oi.product_id = p.product_id
    LEFT JOIN orders AS o
        ON o.order_id = oi.order_id
        AND o.order_status = 'delivered'
    GROUP BY
        cat.category_id,
        cat.category_name,
        p.product_id,
        p.product_name
),
ranked_products AS (
    SELECT
        category_id,
        category_name,
        product_id,
        product_name,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY category_id
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_revenue
)
SELECT
    category_id,
    category_name,
    product_id,
    product_name,
    total_revenue
FROM ranked_products
WHERE revenue_rank = 2
ORDER BY category_id, product_id;
