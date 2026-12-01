-- =====================================================
-- DA 12 TUẦN · NGÀY 1 · BLOCK 3: SQL THỰC CHIẾN (RETAIL)
-- Bảng: superstore  (grain: 1 dòng = 1 sản phẩm trong 1 đơn)
-- Chạy từng câu: đặt con trỏ vào câu → Ctrl + Enter
-- Ghi kết quả chính vào dòng "-- Kết quả:" dưới mỗi bài
-- ⚠️ Luật bảo hiểm: 00:00 chưa xong → dừng, sang Block 4
-- =====================================================


-- Bài 1. Tổng Revenue, tổng Profit và Profit Margin % (làm tròn 2 số thập phân)
-- Gợi ý: Margin = SUM(profit) / SUM(sales) — KHÔNG dùng AVG(profit / sales)
-- Bonus: viết thêm AVG(profit / sales) bên cạnh để so sánh 2 con số

-- Kết quả:
select sum(s.sales) as total_revenue,
sum(profit) as total_profit,
((sum(profit)/sum(sales))*100) as profit_margin
from superstore s  

-- Bài 2. Số đơn hàng, số khách hàng, AOV
-- Gợi ý: nhớ bài học grain hôm qua — đếm đơn thế nào cho đúng?

-- Kết quả:
select count(distinct order_id) as total_orders,
count(distinct s.customer_id ) as total_customer,
(sum(sales)/count(distinct order_id)) as AOV
from superstore s 

-- Bài 3. Revenue, Profit và Margin % theo từng Category, sắp xếp Revenue giảm dần

-- Kết quả:

select s.category ,
sum(s.sales) as total_revenue,
sum(profit) as total_profit,
((sum(profit)/sum(sales))*100) as profit_margin
from superstore s 
group by s.category 

-- Bài 4. Top 10 Sub-Category LỖ nhiều nhất (theo tổng profit)
-- Gợi ý: "lỗ nhiều nhất" = profit âm nhất → sắp xếp theo chiều nào?

-- Kết quả:

SELECT 
    s.sub_category,
    SUM(s.profit) AS total_profit 
FROM superstore s 
GROUP BY  s.sub_category
ORDER BY  total_profit asc 
LIMIT 10;

-- Bài 5. Revenue theo tháng (toàn bộ giai đoạn 2014–2017)
-- Gợi ý: DATE_TRUNC('month', order_date)


-- Kết quả (tháng cao nhất / thấp nhất là tháng nào?):
SELECT 
    TO_CHAR(DATE_TRUNC('month', s.order_date), 'YYYY-MM') AS order_month,
    SUM(s.sales) AS total_sales
FROM superstore s
GROUP BY 1
ORDER BY total_sales desc

SELECT 
    TO_CHAR(DATE_TRUNC('month', s.order_date), 'YYYY-MM') AS order_month,
    SUM(s.sales) AS total_sales
FROM superstore s
GROUP BY 1
ORDER BY total_sales asc
limit 1;


-- Bài 6. Chia các dòng theo mức discount rồi so sánh Revenue, Profit, Margin % mỗi nhóm
--   Nhóm 1: discount = 0
--   Nhóm 2: discount > 0 và <= 0.2
--   Nhóm 3: discount > 0.2
-- Gợi ý: CASE WHEN ... THEN ... END rồi GROUP BY

-- Kết quả:
SELECT 
   case
    when s.discount = 0 then 'discount 0' 
    when s.discount > 0 and s.discount <= 0.2 then 'discount 0-0.2'
    else 'discount >0.2'
    end as nhom_discount,
    ROUND(SUM(s.sales)::NUMERIC, 2) AS total_revenue,
    ROUND(SUM(s.profit)::NUMERIC, 2) AS total_profit,
    ROUND(((SUM(s.profit) / NULLIF(SUM(s.sales), 0)) * 100)::NUMERIC, 2) AS profit_margin_pct
FROM superstore s 
WHERE s.category = 'Furniture'
GROUP BY nhom_discount



-- Bài 7. Top 3 khách hàng theo Revenue trong MỖI Region
-- Gợi ý: Bước 1 (CTE): tính revenue mỗi khách mỗi region
--        Bước 2: ROW_NUMBER() OVER (PARTITION BY region ORDER BY ... DESC)
--        Bước 3: lọc rank <= 3

-- Kết quả:

WITH customer_rev AS (SELECT 
    s.customer_id,
    s.region,
    ROUND(SUM(s.sales)::NUMERIC, 2) AS total_revenue
FROM superstore s
GROUP BY s.customer_id, s.region
),
ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION by region ORDER BY total_revenue DESC) AS rn
    FROM customer_rev
)
SELECT *
FROM ranked
WHERE rn <=3;


-- Bài 8. Tăng trưởng MoM % của Revenue
-- Gợi ý: Bước 1 (CTE): revenue theo tháng (chính là bài 5)
--        Bước 2: LAG(revenue) OVER (ORDER BY month) để lấy tháng trước
--        Bước 3: (tháng này − tháng trước) / tháng trước * 100

-- Kết quả:

WITH monthly AS (
    SELECT 
    TO_CHAR(DATE_TRUNC('month', s.order_date), 'YYYY-MM') AS order_month,
    SUM(s.sales) AS revenue
FROM superstore s
GROUP BY 1),
with_prev AS (
    SELECT order_month,
           revenue,
           LAG(revenue) OVER (ORDER BY order_month) AS prev_revenue
    FROM monthly
)
SELECT *,
       ROUND((revenue - prev_revenue) / prev_revenue * 100, 2) AS mom_pct
FROM with_prev;




-- =====================================================
-- 🧠 CÂU HỎI CỦA SẾP:
-- "Furniture bán được nhiều tiền mà sao lời ít vậy?"
-- Gợi ý: lọc category = 'Furniture', đào xuống sub_category,
--        rồi kết hợp với ý tưởng discount ở bài 6.
-- =====================================================


-- Trả lời sếp (2–3 câu, kèm con số)
-- Furniture lời ít vì 2 lý do: (1)Tỷ trọng doanh thu nhóm discount 0 bé hơn so với toàn cửa hàng  (2) margin nhóm không giảm giá lại thấp hơn so với toàn cửa hàng, con số đã nêu trong bảng 

 
-- 3 insight: 
1 giới hạn đơn discount cho nhóm furniture lại vì margin đơn discount trên 20% đang âm nặng, các đơn có discount cũng không có margin cao
2 Khách hàng ở region central có revenue cao hơn, ưu tiên đẩy thêm đơn hàng cho họ or tăng thêm discount với nhóm khách hàng này
3 chưa nghĩ ra



