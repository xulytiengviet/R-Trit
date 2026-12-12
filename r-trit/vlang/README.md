# Lõi R-Trit cho ngôn ngữ V

[Ngôn ngữ V](https://github.com/xulytiengviet/ngonnguV) · [Thực hành ngôn ngữ](https://xulytiengviet.github.io/ngonnguV/dac-ta.html) · [Giao diện máy đọc](abi.json) · [Mã R](../core.R)

**R + Vlang + CVNSS4.0 + Base27** là kiến trúc chung. Ngôn ngữ V dùng tên CVNSS4.0 và biên dịch sang R. R-Trit cung cấp phép tính, kiểm tra miền dữ liệu và quản lý bộ nhớ. Có thể chọn Vlang cho bốn phép tính theo lô trên Linux. WebR và bản R độc lập dùng cùng giao diện qua mã R. Hai trình dịch đều dùng đuôi .v nên cần chọn đúng lệnh.

## Thử bằng R

Mở R trong thư mục gốc của R-Trit. Bài 040 dùng bộ chuyển mã CVNSS4.0 trước khi đổi ký hiệu thành số. Dưới đây dùng kết quả đã đối chiếu của tiếng “tiếng”.

~~~r
source("r-trit/core.R", encoding="UTF-8")
d <- b27_digits("tizb")
stopifnot(all(d == c(19, 8, 25, 1)))
m <- digits_trit(d)
print(m)
stopifnot(b27_text(trit_digits(m)) == "tizb")
rt_counts(d + 1, 27)
rt_rms(matrix(c(3,4,0,0), nrow=2))
rt_rates(matrix(c(1,2,3,4),2), matrix(c(1,7,3,4),2))
~~~

Bảng chữ cái của bài 040 và 100 gán a–z cho 0–25 và dấu cách ASCII cho 26. Từ chối chữ hoa, dấu câu, xuống dòng và các ký hiệu ngoài bảng để tránh mất dữ liệu âm thầm. Mỗi hàng ba trit cho số d theo công thức d = 9(t₀+1) + 3(t₁+1) + (t₂+1). Khôi phục chuỗi mã và khôi phục nguyên văn là hai phép khác nhau. Ví dụ “sẽ” và “soec” có chung mã “ses”. Giữ bản gốc khi cần khôi phục chính xác. Bảng này chỉ dùng cho bài học, tách biệt với dạng tệp B27T và ID mô hình.

## Bật Vlang

Trên Linux x86-64, cần R từ 4.5 kèm tệp tiêu đề, GCC và [V 0.5.3](https://github.com/vlang/v/releases/tag/0.5.3) trong PATH. Lệnh bash tạo hai thư viện cạnh nhau. Biên dịch từ nguồn tin cậy. Chế độ yêu cầu Vlang sẽ báo lỗi nếu thiếu thư viện.

~~~sh
bash r-trit/vlang/build.sh
Rscript --vanilla r-trit/vlang/check.R --vlang
Rscript --vanilla r-trit/vlang/compare.R
node r-trit/bridge.cjs --vlang 21 "tôi yêu việt"
node r-trit/session.test.cjs --vlang
~~~

Trong phiên R đã nạp core.R, gọi `rt_use_vlang("r-trit/vlang/rtrit.so")` rồi chạy lại ví dụ. `rt_backend()` cho biết chế độ đã chọn. `rt_use_vlang(NULL)` trả về R. Với Windows, macOS hoặc trình duyệt, dùng bản R mặc định. Chưa phát hành bản native cho các nền tảng này.

| Hàm R | Tên đăng ký | Hợp đồng |
|---|---|---|
| digits_trit | trits | Số nguyên 0..26, trả ma trận n × 3, mỗi hàng một ký hiệu |
| rt_counts | counts | ID 1..k, tối đa 10 triệu ô, trả cả các ô 0 |
| rt_rms | rms | Mỗi cột là một khung hữu hạn, trả căn trung bình bình phương |
| rt_rates | edit | Mỗi cột là một cặp dãy ID nguyên không âm, khoảng cách Levenshtein chia số hàng của bảng gốc. Tối đa 50 triệu ô tính toán trên cả lô |

Lớp C đăng ký các hàm .Call, kiểm tra kiểu và kích thước, cấp bộ đệm cho V. V dùng i32 và f64, xử lý đồng bộ từng lô, không giữ con trỏ sau khi trả về. Mảng theo cột của R. Cờ -gc none chỉ áp dụng cho các hàm này vì bộ nhớ đệm được R quản lý. Hàm edit_rate dùng R cho dãy rỗng, dữ liệu thiếu và kiểu ngoài đường xử lý chuỗi. Không có phép tính nào yêu cầu mô hình ASR hoặc TTS.

## Dùng lại một phiên R

Cần Node.js 20 trở lên và gói jsonlite trong R. Giao diện run cũ vẫn nhận một yêu cầu. Lệnh all và createSession dùng lại tiến trình R. Mỗi phiên xử lý tuần tự, một lỗi dữ liệu không làm thay đổi thứ tự phản hồi. Giới hạn mỗi yêu cầu 15 giây, phản hồi 2 MiB. Bài chuyển mã cần CVNSS_CONVERTER đúng mã băm trong hợp đồng. Không đưa dữ liệu riêng lên dịch vụ công cộng.

~~~js
const {createSession} = require('./r-trit/bridge.cjs');
async function main() {
  const s = createSession({vlang:true});
  try {
    for (const sentence of ['tôi yêu việt', 'tôi yêu tiếng việt']) {
      console.log((await s.run(21, sentence)).result);
    }
  } finally { s.close(); }
}
main().catch(console.error);
~~~

Trường engine cho biết chế độ phiên. Các bài 31–100 dùng mã giáo trình R độc lập. Phép đo compare.R kiểm tra kết quả trước khi lấy trung vị 7 lượt với dữ liệu mô phỏng, gồm bước kiểm tra đầu vào và gọi thư viện. Số đo áp dụng cho máy đang chạy. Tác vụ nhỏ có thể nhanh hơn với R. Mã nguồn V được đồng bộ có kiểm tra mã băm ở kho ngonnguV.
