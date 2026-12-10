Important name column
+ customer_
customer_id, customer_unique_id, customer_zip_code_prefix

+ geolocation_
geolocation_zip_code_prefix

+ Order_items_
order_id, order_item_id, product_id, seller_id

+ Order_payments_
order_id

+ Order_reviews_
order_id

+ Order_
order_id, customer_id, 

+ Product_
product_id, 

+ Seller_
seller_id, seller_zip_code_prefix
   
—————————————————————————————————————————————————
JOIN Table

- Customer (customer_id) can JOIN Order (customer_id)
- Order (order_id) can JOIN Order_item, Order_payment, Order_review (order_id)
- Product (product_id) can JOIN Order_items (product_id)
- Seller (seller_id) can JOIN Order_items (seller_id)
- Geolocation (geolocation_zip_code_prefix) can JOIN customer (customer_zip_code_prefix)
- Geolocation (geolocation_zip_code_prefix) can JOIN seller (seller_zip_code_prefix)

