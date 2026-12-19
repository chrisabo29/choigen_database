# CHOIGEN · Database

Kho dữ liệu của đồ án CHOIGEN lưu danh mục sản phẩm để người dùng tìm kiếm, so sánh và xem đề xuất. MySQL 8.0 trở lên quản lý các bảng trong `choigen_db`. Nhóm dùng InnoDB để duy trì quan hệ giữa các bảng và `utf8mb4` để lưu văn bản tiếng Việt.

## Tổ chức dữ liệu

| Nhóm | Bảng | Vai trò |
|---|---|---|
| Danh mục | `brands`, `products` | Lưu thương hiệu và sản phẩm, gồm nhóm hàng, giá, lượt bán và liên kết |
| Thông số | `product_specs` | Lưu thông số dạng JSON để mỗi nhóm hàng có thể có thuộc tính riêng |
| Đánh giá | `product_ratings` | Tổng hợp điểm trung bình, số lượt và phân bố từ 1 đến 5 sao |
| Quảng cáo | `brand_ads` | Lưu hình ảnh, vị trí và thứ tự hiển thị theo thương hiệu |
| Tài khoản | `users` | Lưu thông tin đăng nhập, họ tên và vai trò |
| Lịch sử | `comparison_history` | Gắn kết quả đã lưu với người dùng, thứ tự sản phẩm và ghi chú |

Một thương hiệu có thể có nhiều sản phẩm và quảng cáo. Mỗi sản phẩm có tối đa một bản ghi thông số và một bản ghi đánh giá tổng hợp.

Một người dùng có thể lưu nhiều lần so sánh. Mỗi lần lưu tham chiếu tối đa bốn sản phẩm theo thứ hạng. Khi xem lại, giá và tên được lấy từ danh mục hiện tại nên có thể khác thời điểm lưu.

## Các tệp trong thư mục gốc

- [choigen_create_database.sql](choigen_create_database.sql) tạo cơ sở dữ liệu, bảy bảng và các ràng buộc.
- [choigen_insert_data.sql](choigen_insert_data.sql) nạp dữ liệu mẫu.
- [choigen_data.xlsx](choigen_data.xlsx) là bảng tính tham khảo. Có thể khởi tạo hệ thống chỉ với hai tệp SQL.

## Khởi tạo dữ liệu mẫu

Dùng MySQL Workbench để kết nối đến máy chủ MySQL bằng tài khoản có quyền tạo cơ sở dữ liệu, tạo bảng và thêm dữ liệu.

1. Dùng môi trường mới hoặc kiểm tra `choigen_db` chưa có dữ liệu. Chạy lại tệp nạp mẫu có thể gây trùng khóa.
2. Chọn **File → Open SQL Script**, mở `choigen_create_database.sql` rồi thực thi toàn bộ tệp.
3. Mở và thực thi toàn bộ `choigen_insert_data.sql` trên cùng máy chủ.
4. Chạy truy vấn sau để kiểm tra cấu trúc và tìm nhóm có đủ sản phẩm cho một lần so sánh.

```sql
USE choigen_db;
SHOW TABLES;
SELECT product_group, COUNT(*) AS so_san_pham
FROM products
GROUP BY product_group
HAVING COUNT(*) >= 2
ORDER BY so_san_pham DESC;
```

Sau khi thấy đủ bảy bảng và các nhóm sản phẩm, đặt `DB_NAME=choigen_db` trong `.env` của Backend. Khởi động Backend rồi mở Frontend và tìm theo một tên nhóm vừa truy vấn.

## Kho mã liên quan

- [Backend](https://github.com/chrisabo29/choigen_backend) truy vấn MySQL và tính thứ hạng.
- [Frontend](https://github.com/chrisabo29/choigen_frontend) hiển thị danh mục và bảng so sánh.
