-- =====================================================
-- DA 12 TUẦN · NGÀY 3 · PHÂN TÍCH KHÁCH HÀNG: RETENTION & CHURN
-- Kỹ năng mới: LEFT JOIN, anti-join (tìm cái "không có")
-- Vì sao học bài này: tin tuyển dụng mục tiêu số 1 yêu cầu
-- "phân tích retention, churn" → hôm nay bạn làm đúng việc đó.
-- Dùng bảng: superstore (hoặc fact_sales + dim_customer)
-- =====================================================


-- ─────────────────────────────────────────────────────
-- PHẦN 1 · KHÁCH MỚI MỖI NĂM
-- ─────────────────────────────────────────────────────

-- Bài 1. Ngày mua ĐẦU TIÊN của mỗi khách hàng
-- Gợi ý: MIN(order_date), GROUP BY customer_id

select customer_id ,min(order_date) as first_buy
from superstore s 
group by s.customer_id 

select count(distinct customer_id) from superstore s 


-- Kết quả (có bao nhiêu dòng? con số đó có khớp với số khách không?): cả 2 đều là 793 dòng, khớp 


-- Bài 2. Mỗi năm có bao nhiêu KHÁCH MỚI?
--   (khách mới của năm X = khách có lần mua đầu tiên rơi vào năm X)
-- Gợi ý: bọc bài 1 vào CTE, rồi EXTRACT(YEAR FROM ...) và COUNT

with first_purchase as (select customer_id ,min(order_date) as first_buy
from superstore s 
group by s.customer_id ) 
SELECT EXTRACT(YEAR FROM first_buy) AS nam,
       COUNT(customer_id) AS so_khach_moi
FROM first_purchase
GROUP BY nam
ORDER BY nam;

-- Kết quả: Số khách mới giảm theo từng năm với tốc độ rất nhanh 


-- Bài 3. Mỗi năm có bao nhiêu khách ACTIVE (có mua ít nhất 1 lần trong năm)?
-- Gợi ý: nhớ bài học grain, đếm khách thế nào cho đúng?

select extract(year from order_date) as nam ,
count(distinct customer_id) as so_khach_active
from superstore s 
group by nam
order by nam;

-- Kết quả: số khách active dao động theo từng năm nhưng xu hướng tăng


-- ─────────────────────────────────────────────────────
-- PHẦN 2 · CHURN BẰNG LEFT JOIN 🔥 (phần chính)
-- ─────────────────────────────────────────────────────

-- Bài 4. Có bao nhiêu khách mua năm 2016 nhưng KHÔNG quay lại mua năm 2017?
--   Bước 1: CTE kh_2016 = danh sách khách (DISTINCT) có mua năm 2016
--   Bước 2: CTE kh_2017 = danh sách khách có mua năm 2017
--   Bước 3: kh_2016 LEFT JOIN kh_2017 ... WHERE (cột của kh_2017) IS NULL
--   Bước 4: COUNT(*) số khách bị mất

with kh_2016 as (select  distinct customer_id from superstore s where extract(year from order_date) = 2016 ),
kh_2017 as (select  distinct customer_id from superstore s where extract(year from order_date) = 2017 )
select count(*) as so_khach_mat from kh_2016 a
left join kh_2017 b  
on a.customer_id = b.customer_id
where b.customer_id is null


-- Kết quả: số khách mất là 80


-- Bài 5. Churn rate 2016 → 2017 = số khách bị mất / số khách active 2016 × 100
--   (Lấy số từ bài 3 và bài 4, tính tay cũng được)

-- Kết quả: 12,53%


-- ─────────────────────────────────────────────────────
-- PHẦN 3 · KHÁCH CÓ QUAY LẠI KHÔNG?
-- ─────────────────────────────────────────────────────

-- Bài 6. Mỗi khách đã đặt bao nhiêu ĐƠN? Sau đó tính:
--   - Trung bình mỗi khách bao nhiêu đơn
--   - Bao nhiêu % khách có từ 2 đơn trở lên (repeat purchase rate)
-- Gợi ý: CTE đếm đơn mỗi khách → tầng ngoài dùng AVG và
--        COUNT(*) FILTER (WHERE so_don >= 2)  hoặc  SUM(CASE WHEN ...)

WITH don_moi_khach AS (
    SELECT customer_id,
           COUNT(distinct order_id) AS so_don
    FROM superstore
    GROUP BY customer_id
)
SELECT AVG(so_don) AS tb_don_moi_khach,
       COUNT(*) FILTER (WHERE so_don >= 2) * 100.0 / COUNT(*) AS pct_quay_lai
FROM don_moi_khach

-- Kết quả: tb đơn mỗi khách là 6.3, pct quay lại là 98.4% 


-- ─────────────────────────────────────────────────────
-- BONUS (còn sức thì làm)
-- ─────────────────────────────────────────────────────

-- Bài 7. Doanh thu mỗi năm đến từ KHÁCH MỚI bao nhiêu, KHÁCH QUAY LẠI bao nhiêu?
-- Gợi ý: JOIN superstore với CTE bài 1 theo customer_id,
--        CASE WHEN năm mua = năm mua đầu tiên THEN 'Khách mới' ELSE 'Quay lại' END




-- Kết quả:


-- Bài 8. Trung bình bao nhiêu NGÀY thì một khách quay lại mua tiếp?
-- Gợi ý: Bước 1: lấy DISTINCT customer_id, order_id, order_date (1 dòng = 1 đơn)
--        Bước 2: LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date)
--        Bước 3: order_date - ngày_đơn_trước  (PostgreSQL trừ 2 ngày ra số ngày)
--        Bước 4: AVG(...)

-- Kết quả:


-- =====================================================
-- 💡 VIẾT 2 INSIGHT (khuôn 3 phần: hiện tượng + số → so với gì → sếp lo gì)
-- Gợi ý: nhìn bài 2 và bài 5 CẠNH NHAU, bạn thấy câu chuyện gì?
-- =====================================================
-- Insight 1:

--
-- Insight 2:
--
-- 🤔 Câu hỏi phản biện: Dữ liệu bắt đầu từ năm 2014. Vậy con số "khách mới
--    năm 2014" ở bài 2 có thật sự là khách MỚI không?
--
