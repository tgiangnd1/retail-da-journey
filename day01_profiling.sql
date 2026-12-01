-- =====================================================
-- DA 12 TUẦN · NGÀY 1 · BLOCK 2: PROFILING DỮ LIỆU
-- Chạy từng câu: đặt con trỏ vào câu đó rồi bấm Ctrl + Enter
-- Viết kết quả bạn thấy vào dòng "-- Kết quả:" bên dưới mỗi câu
-- =====================================================


-- Câu 1a. Bảng có bao nhiêu DÒNG?

-- Kết quả: 9994

-- Câu 1b. Có bao nhiêu ĐƠN HÀNG thật? (nhớ lỗi số 1 ở Block 1)

-- Kết quả:5009


-- Câu 1c. Có bao nhiêu KHÁCH HÀNG?

-- Kết quả:793

-- select COUNT(DISTINCT Customer_ID) from superstore s

-- Câu 2. Dữ liệu chạy từ ngày nào đến ngày nào?

-- Kết quả:2014-01-03 đến 2017-12-30

--select min(order_date), max(s.order_date ) from superstore s 

-- Câu 3a. Có cột nào bị NULL không?
-- Gợi ý: COUNT(*) đếm mọi dòng, còn COUNT(ten_cot) bỏ qua dòng NULL → so sánh 2 con số

-- Kết quả: không

-- select count(order_id)  from superstore s where order_id is not null

-- Câu 3b. Có dòng nào bị TRÙNG không?
-- Gợi ý: "trùng" nghĩa là cùng order_id VÀ cùng product_id xuất hiện hơn 1 lần → GROUP BY ... HAVING

-- Kết quả: không ?? tôi ko biết nữa 

select order_id , count(distinct (s.product_id)) from superstore s 
group by s.order_id   

-- Câu 4. Trung bình 1 đơn hàng có mấy dòng?
-- Gợi ý: dùng lại kết quả câu 1a và 1b

-- Kết quả: độ khoảng 2 dòng 


-- 🤔 Nhận xét của bạn (2–3 câu): grain (1 dòng = ?) của bảng superstore là gì?
-- 1 dòng tương ứng với 1 mã sản phầm trong 1 đơn hàng mà khách hàng đặt 
