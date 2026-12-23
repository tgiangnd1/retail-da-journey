-- =====================================================
-- DA 12 TUẦN · NGÀY 4 · PHÂN KHÚC KHÁCH HÀNG RFM
-- Kỹ năng mới: NTILE (chia nhóm đều), ghép nhiều CTE thành 1 phân tích
-- RFM là kỹ thuật phân khúc khách hàng kinh điển nhất của ngành retail:
--   R (Recency)   = lần mua gần nhất cách đây bao nhiêu ngày?  (càng ít càng tốt)
--   F (Frequency) = đã mua bao nhiêu đơn?                       (càng nhiều càng tốt)
--   M (Monetary)  = đã chi bao nhiêu tiền?                      (càng nhiều càng tốt)
-- Ngày mốc để tính Recency: '2017-12-31' (ngày cuối của dữ liệu)
-- =====================================================


-- ─────────────────────────────────────────────────────
-- BƯỚC 1 · TÍNH R, F, M CHO MỖI KHÁCH
-- ─────────────────────────────────────────────────────

-- Bài 1. Mỗi khách 1 dòng gồm: customer_id, recency_days, frequency, monetary
-- Gợi ý:
--   recency_days = DATE '2017-12-31' - MAX(order_date)
--   frequency    = nhớ bài học grain: đếm đơn thế nào cho đúng?
--   monetary     = SUM(sales)
-- Kiểm tra: kết quả phải có đúng bao nhiêu dòng?

select customer_id, 
(DATE '2017-12-31' - MAX(order_date)) as recency_days,
count(distinct order_id) as frequency,
sum(sales) as monetary
from superstore s 
group by customer_id 


-- Kết quả (khách có recency nhỏ nhất / frequency lớn nhất là bao nhiêu?): khách có recency nhỏ nhất là 1, frequency lớn nhất là 17


-- ─────────────────────────────────────────────────────
-- BƯỚC 2 · CHẤM ĐIỂM 1–4 BẰNG NTILE
-- ─────────────────────────────────────────────────────
-- NTILE(4) OVER (ORDER BY cot) chia các dòng thành 4 nhóm ĐỀU NHAU, đánh số 1→4
-- theo thứ tự sắp xếp. Giống chia 100 học sinh theo điểm thành 4 tốp, mỗi tốp 25 người.

-- Bài 2. Bọc bài 1 vào CTE, thêm 2 cột:
--   r_score = NTILE(4) OVER (ORDER BY recency_days ___)   -- mua GẦN đây nhất phải được điểm 4
--   f_score = NTILE(4) OVER (ORDER BY frequency ___)      -- mua NHIỀU nhất phải được điểm 4
-- ⚠️ Suy nghĩ kỹ chiều sắp xếp (ASC hay DESC) cho từng cột!

with rfm as (select customer_id, 
(DATE '2017-12-31' - MAX(order_date)) as recency_days,
count(distinct order_id) as frequency,
sum(sales) as monetary
from superstore s 
group by customer_id 
)
select *,
NTILE(4) OVER (ORDER BY recency_days DESC) as r_score,
NTILE(4) OVER (ORDER BY frequency ASC) as f_score,
NTILE(4) OVER (ORDER BY monetary ASC) as m_score
from rfm 

-- Kiểm tra: mỗi mức điểm có khoảng bao nhiêu khách?
Mỗi mức điểm có khoảng 199 khách hàng


-- ─────────────────────────────────────────────────────
-- BƯỚC 3 · GẮN NHÃN PHÂN KHÚC (ma trận 2×2 theo R và F)
-- ─────────────────────────────────────────────────────
--                     F cao (f_score 3–4)      F thấp (f_score 1–2)
--   R cao (3–4)       '1. Trung thành'         '2. Tiềm năng'
--   R thấp (1–2)      '3. Nguy cơ rời bỏ'      '4. Ngủ đông'

-- Bài 3. Thêm cột segment bằng CASE WHEN (nhớ: CASE xét từ trên xuống!)

with rfm as (select customer_id, 
(DATE '2017-12-31' - MAX(order_date)) as recency_days,
count(distinct order_id) as frequency,
sum(sales) as monetary
from superstore s 
group by customer_id 
), 
scored as (select *,
NTILE(4) OVER (ORDER BY recency_days DESC) as r_score,
NTILE(4) OVER (ORDER BY frequency ASC) as f_score,
NTILE(4) OVER (ORDER BY monetary ASC) as m_score
from rfm )
SELECT *,
       CASE
           WHEN r_score >= 3 AND f_score >= 3 THEN '1. Trung thành'
           WHEN r_score >= 3 and f_score <= 2 THEN '2. Tiềm năng'
           WHEN r_score <= 2 and f_score >= 3 THEN '3. Nguy cơ rời bỏ'
           ELSE '4. Ngủ đông'
       END AS segment
FROM scored;



-- ─────────────────────────────────────────────────────
-- BƯỚC 4 · BÁO CÁO PHÂN KHÚC
-- ─────────────────────────────────────────────────────

-- Bài 4. Mỗi segment: số khách, % số khách, tổng monetary, % doanh thu,
--        recency trung bình, frequency trung bình
-- Gợi ý % : SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER ()
--          (window function bọc ngoài hàm tổng hợp = "tổng của tất cả các nhóm")
-- Sanity check: cột % doanh thu cộng lại phải = 100%


with rfm as (select customer_id, 
(DATE '2017-12-31' - MAX(order_date)) as recency_days,
count(distinct order_id) as frequency,
sum(sales) as monetary
from superstore s 
group by customer_id 
), 
scored as (select *,
NTILE(4) OVER (ORDER BY recency_days DESC) as r_score,
NTILE(4) OVER (ORDER BY frequency ASC) as f_score,
NTILE(4) OVER (ORDER BY monetary ASC) as m_score
from rfm ), 
segmented as (SELECT *,
       CASE
           WHEN r_score >= 3 AND f_score >= 3 THEN '1. Trung thành'
           WHEN r_score >= 3 and f_score <= 2 THEN '2. Tiềm năng'
           WHEN r_score <= 2 and f_score >= 3 THEN '3. Nguy cơ rời bỏ'
           ELSE '4. Ngủ đông'
       END AS segment
FROM scored)
select segment, 
count(*) as so_khach, 
round(count(*) * 100 /sum(count(*)) over (), 1) as pct_khach,
ROUND(SUM(monetary), 0) AS doanh_thu,
ROUND(SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER (), 1) AS pct_doanh_thu,
ROUND(AVG(recency_days), 0) AS tb_recency,
ROUND(AVG(frequency), 1) AS tb_frequency
from segmented
group by segment
ORDER BY segment;

-- Kết quả:


-- =====================================================
-- 💡 INSIGHT VÀ ĐỀ XUẤT
-- Câu hỏi của sếp: "Tháng sau có ngân sách cho 1 chiến dịch giữ chân khách.
--                   Nên nhắm vào nhóm nào? Vì sao?"
-- =====================================================
-- Trả lời sếp (kèm con số):
-- Chúng ta nên nhắm vào nhóm nguy cơ rời bỏ, vì phần trăm doanh thu của họ là 25.5 trong khi nhóm tiềm năng và ngủ đông chỉ là 15.5 và 19.7
