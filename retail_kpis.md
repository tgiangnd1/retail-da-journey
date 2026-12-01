# 📒 Retail KPI Cheat Sheet — Ngày 1

> Tự viết bằng lời của bạn. Không copy từ Google, nếu không biết thì đoán trước rồi tra sau.
> Mỗi KPI trả lời 4 câu: **Định nghĩa · Công thức · Viết bằng cột nào trong bảng `superstore` · Nếu giảm thì sếp lo gì?**

---

## 1. Revenue (Doanh thu)
- Định nghĩa: Là số tiền thu được khi bán sản phẩm 
- Công thức: Giá x số lượng 
- Cột trong `superstore`: cột sales 
- Nếu giảm, sếp lo: sụt giảm lợi nhuận

## 2. Orders (Số đơn hàng)
- Định nghĩa: đơn giản là số đơn hàng được bán ra 
- Công thức: Không có
- Cột trong `superstore`: COUNT(DISTINCT order_id)
- ⚠️ Gợi ý: 1 dòng trong bảng có phải là 1 đơn không?
- Nếu giảm, sếp lo: Số lượng đơn hàng ít đi từ đó sụt giảm doanh thu 

## 3. AOV — Average Order Value (Giá trị đơn trung bình)
- Định nghĩa: Là trung bình 1 đơn hàng có giá trị bao nhiêu 
- Công thức: Revenue/ Orders
- Cột trong `superstore`: SUM(sales) / COUNT(DISTINCT order_id)
- Nếu giảm, sếp lo: Khách mua ít món hơn, giá trị món hàng bán trong đơn kém 

## 4. UPT — Units per Transaction (Số sản phẩm / đơn)
- Định nghĩa: Là 1 đơn bán được bao nhiêu sản phẩm
- Công thức: sum(quantity)/count(distinct order_id)
- Cột trong `superstore`: Quantity 
- Nếu giảm, sếp lo: bán được ít món hơn trong một đơn

## 5. Gross Profit (Lợi nhuận gộp)
- Định nghĩa: Doanh thu − Giá vốn hàng bán (COGS)
- Công thức: Doanh thu - chi phí
- Cột trong `superstore`: Profit
- Nếu giảm, sếp lo: Giảm biên độ lợi nhuận

## 6. Profit Margin % (Biên lợi nhuận)
- Định nghĩa: Là tỉ suất lợi nhuận trên doanh thu 
- Công thức: Profit/Revenue 
- Cột trong `superstore`: không có cột nào như vậy
- Nếu giảm, sếp lo: Bán nhiều mà chả lãi mấy

## 7. Discount Rate (Tỷ lệ giảm giá)
- Định nghĩa: Đơn giản là giảm giá thôi
- Công thức: không có
- Cột trong `superstore`: Discount
- Nếu tăng, sếp lo: Bán nhiều như lãi mỏng, tốn công 

## 8. MoM Growth % (Tăng trưởng so với tháng trước)
- Định nghĩa: Là tăng trưởng về doanh thu or lợi nhuận so với tháng trước
- Công thức: (tháng này - tháng trước)/tháng trước *100
- Cột trong `superstore`: 
Sum(sales)  của tháng này theo order date - sum(sales) của tháng trước/ sum(sales) của tháng trước 
- Nếu âm nhiều tháng liền, sếp lo: phá sản 

---

## 🧠 Câu hỏi suy nghĩ (bonus)
1. Revenue tăng nhưng Profit giảm: có thể vì những lý do gì?
Answer: vì đẩy quá nhiều mã giảm giá hoặc chi phí đang quá cao so với giá bán


2. AOV tăng mà Orders giảm mạnh: tốt hay xấu?
vì orders là mẫu số của công thức nên aov tăng là tốt chỉ khi orders cũng đứng yên or giảm xíu hoặc tăng, còn giảm mạnh thì có vẻ là xấu rồi 


3. Theo bạn, KPI nào quan trọng nhất với một chuỗi bán lẻ đang lỗ? Vì sao?
 MoM Growth % là quan trọng, vì đang lỗ thì phải biết sự phát triển hiện tại có là đang đi lên hay đi xuống, tiếp tục gồng lỗ hay là cắt luôn 
Quan trọng hơn là xem xem biên độ lợi nhuận cao đang ở món nào ngành nào để check xem hướng đi tiép theo

