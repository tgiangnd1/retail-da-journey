-- =====================================================
-- DA 12 TUẦN · NGÀY 2 · TỪ BẢNG PHẲNG SANG STAR SCHEMA + JOIN
-- Bạn từng thiết kế star schema cho cửa hàng thật, hôm nay biến nó thành SQL.
-- Con số "neo" để đối chiếu: tổng sales của superstore = 2,297,200.86
-- =====================================================


-- ─────────────────────────────────────────────────────
-- PHẦN 1 · THIẾT KẾ TRÊN GIẤY (10 phút, chưa viết code)
-- Chia 21 cột của superstore vào 3 bảng. Mỗi cột chỉ nằm ở 1 chỗ
-- (trừ khóa dùng để nối bảng).
-- ─────────────────────────────────────────────────────
-- dim_customer (khóa: customer_id): customer name, segment,
--
-- dim_product  (khóa: product_id): category, sub-category, product name
--
-- fact_sales   (grain: 1 dòng = 1 sản phẩm trong 1 đơn hàng):  Primary Key: Order ID, FK:customer_id, product_id / có order date, ship date, ship mode, sales, quantity, discount, profit ,country, city, state, region 
--
-- ❓ Cột region, city, state nên nằm ở dim_customer hay fact_sales? Vì sao?
--    (Đừng đoán, hãy viết 1 query kiểm chứng: mỗi khách có mua ở nhiều region không?)
--


SELECT customer_id,
       COUNT(DISTINCT region) AS so_region
FROM superstore
GROUP BY customer_id
HAVING COUNT(DISTINCT region) > 1;



-- ─────────────────────────────────────────────────────
-- PHẦN 2 · TẠO BẢNG
-- Cú pháp mới: CREATE TABLE ten_bang AS SELECT ...
-- ─────────────────────────────────────────────────────

-- 2a. dim_customer (gợi ý: SELECT DISTINCT các cột của khách hàng)

CREATE TABLE dim_customer AS
SELECT DISTINCT customer_id, customer_name, segment
FROM superstore;

-- 2b. dim_product

CREATE TABLE dim_product AS
SELECT DISTINCT product_id, category, sub_category, product_name
FROM superstore;

-- 2c. fact_sales	

create table fact_sales as 
select row_id, order_id, customer_id, product_id, order_date, ship_date, ship_mode, country, city, state, postal_code, region, sales, quantity, discount, profit
from superstore;

-- ─────────────────────────────────────────────────────
-- PHẦN 3 · KIỂM TRA KHÓA (bước DA giỏi không bao giờ bỏ qua)
-- Khóa của bảng dim phải DUY NHẤT: mỗi customer_id / product_id chỉ có 1 dòng.
-- ─────────────────────────────────────────────────────

-- 3a. dim_customer: có customer_id nào xuất hiện > 1 lần không?
--     (GROUP BY ... HAVING COUNT(*) > 1, giống bài 3b ngày 1)

-- Kết quả:


-- 3b. dim_product: có product_id nào xuất hiện > 1 lần không?

-- Kết quả:


-- ─────────────────────────────────────────────────────
-- PHẦN 4 · JOIN VÀ ĐỐI CHIẾU
-- ─────────────────────────────────────────────────────

-- 4a. JOIN fact_sales với dim_product, tính Revenue theo category.
--     Cộng revenue các category lại: có ra đúng 2,297,200.86 không?

-- Kết quả:

SELECT p.category,
       SUM(f.sales) AS revenue
FROM fact_sales f
JOIN dim_product p
    ON f.product_id = p.product_id          -- nối 2 bảng bằng cột chung nào?
GROUP BY p.category;


SELECT SUM(f.sales) AS revenue_sau_join,
       COUNT(*)     AS so_dong_sau_join
FROM fact_sales f
JOIN dim_product p
    ON f.product_id = p.product_id;

-- 4b. Nếu KHÔNG khớp: giải thích vì sao JOIN lại làm "đẻ" thêm doanh thu?
--     Rồi sửa dim_product cho đúng (gợi ý: mỗi product_id chỉ giữ 1 tên,
--     có thể dùng ROW_NUMBER như bài 7 hôm qua, hoặc MIN(product_name)).

-- Giải thích:

	Gốc	Sau JOIN	Lệch
Số dòng	9,994	10,331	+337 dòng
Revenue	2,297,200.86	2,394,666.53	+97,465.67 (~4.2%)

Vì mỗi lần bán một sản phẩm trong 32 mã đó đều bị nhân đôi. Một mã được bán 10 lần thì đẻ thêm 10 dòng, chứ không phải 1. Lỗi ở bảng dim nhân lên theo số giao dịch trong bảng fact.


-- 4c. Chạy lại 4a sau khi sửa. Đã khớp chưa?

-- Kết quả:


DROP TABLE dim_product;

CREATE TABLE dim_product AS
WITH numbered AS (
    SELECT product_id, category, sub_category, product_name,
           ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY product_name) AS rn
    FROM superstore
)
SELECT product_id, category, sub_category, product_name
FROM numbered
WHERE rn = 1;

-- ─────────────────────────────────────────────────────
-- PHẦN 5 · BONUS: Revenue theo segment của khách (JOIN fact_sales với dim_customer)
-- ─────────────────────────────────────────────────────

-- Kết quả:
