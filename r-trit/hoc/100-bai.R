# R-Trit | 100 bài thực hành xử lý tiếng Việt • Long Ngo
# R >= 4.5, UTF-8 • Chạy Rscript --vanilla 100-bai.R 42 hoặc Rscript --vanilla 100-bai.R all
# Trong RStudio dùng source("100-bai.R", encoding="UTF-8") rồi gọi rt_lab(42).
# Mỗi bài là một hàm độc lập. Thử thay dữ liệu và điều chỉnh stopifnot theo giả thuyết mới.
# Dữ liệu nhỏ dùng để học. Các cặp mã mẫu đã đối chiếu với converter 5.0.0-audit-safe.
# GPL-3.0-or-later • https://github.com/xulytiengviet/R-Trit
bai <- list()

# @ 001|Đếm tiếng trong một câu|1|Tokenizer
# ? Câu “tôi yêu tiếng Việt” có bao nhiêu đơn vị nếu lấy mỗi dãy chữ làm một tiếng?
# > Đưa chữ hoa về chữ thường để Việt và việt có cùng khóa. Tìm các đoạn liên tiếp gồm chữ cái hoặc dấu tổ hợp Unicode.
# > Lấy các đoạn khớp theo thứ tự rồi đếm. Dấu phẩy, nếu có, chỉ ngăn cách hai đoạn.
# = Có bốn tiếng. Khi làm từ điển theo từ, người gán nhãn có thể ghép “tiếng Việt” thành một đơn vị.
# + Thử “ĐHQG-HCM, 2026!” và giải thích vì sao số bị bỏ qua.
bai[["001"]] <- function() {
  x <- tolower("tôi yêu tiếng Việt")
  m <- gregexpr("[\\p{L}\\p{M}]+", x, perl = TRUE)
  tieng <- regmatches(x, m)[[1]]
  r <- list(so_tieng = length(tieng), day = tieng)
  stopifnot(r$so_tieng == 4, tieng[4] == "việt")
  r
}

# @ 002|Lập bảng tần suất tiếng|1|Vcorplus
# ? Tìm các tiếng xuất hiện nhiều nhất trong “tôi học tiếng Việt tôi học toán”.
# > Tách câu đã chuẩn hóa khoảng trắng. Dùng unique để giữ thứ tự xuất hiện khi hai tiếng có cùng số lần.
# > Đổi mỗi tiếng thành chỉ số bằng match, đếm bằng tabulate rồi sắp giảm dần.
# = “tôi” và “học” cùng xuất hiện hai lần. Tổng cột đếm phải bằng bảy, kể cả khi nhiều tiếng đồng hạng.
# + Thêm “tôi” ở cuối và tính tần suất tương đối của tiếng đứng đầu.
bai[["002"]] <- function() {
  x <- strsplit(tolower("tôi học tiếng Việt tôi học toán"), " ")[[1]]
  v <- unique(x)
  n <- tabulate(match(x, v))
  r <- sort(setNames(n, v), decreasing = TRUE, method = "radix")
  stopifnot(sum(r) == 7, r["học"] == 2, r["tôi"] == 2)
  r
}

# @ 003|Độ đa dạng từ vựng theo tiếng|1|Vcorplus
# ? Hai đoạn dài khác nhau có thể so sánh trực tiếp bằng tỉ số type–token (TTR) không?
# > Tách sáu lượt tiếng, gom các lần lặp của “tôi” vào một loại. TTR bằng số loại chia số lượt.
# > Nối đoạn với chính nó rồi tính lại. Giữ nguyên số loại trong khi mẫu số tăng gấp đôi.
# = TTR từ 5/6 xuống 5/12 dù nội dung chỉ lặp lại. Hãy so sánh trên các cửa sổ cùng độ dài.
# + Tính TTR cho hai nửa dài ba tiếng và lấy trung bình. Nếu đầu vào rỗng nên trả gì?
bai[["003"]] <- function() {
  x <- strsplit(tolower("tôi học tôi yêu tiếng Việt"), " ")[[1]]
  ttr <- function(z) if (length(z)) length(unique(z))/length(z) else NA_real_
  r <- c(goc = ttr(x), lap = ttr(c(x, x)))
  stopifnot(r[1] == 5/6, r[2] == 5/12, is.na(ttr(character())))
  r
}

# @ 004|Bigram và thứ tự tiếng|1|kifa
# ? Liệt kê mọi cặp tiếng kề nhau của “tôi yêu tiếng Việt” theo thứ tự đọc.
# > Bỏ tiếng cuối để tạo vế trái. Bỏ tiếng đầu để tạo vế phải. Hai dãy mới có cùng độ dài.
# > Ghép từng cặp cùng vị trí. Với n tiếng trong một câu có n − 1 cặp khi n dương.
# = Ba bigram chia sẻ tiếng ở vùng chồng lấn. Ghép hai câu trước khi đếm có thể sinh cặp giả qua dấu chấm.
# + Đếm riêng từng câu của “Tôi học. Em đọc.” và so với cách xóa dấu chấm trước.
bai[["004"]] <- function() {
  x <- strsplit(tolower("tôi yêu tiếng Việt"), " ")[[1]]
  r <- paste(head(x, -1), tail(x, -1))
  stopifnot(length(r) == 3, r[3] == "tiếng việt")
  r
}

# @ 005|Trigram và cửa sổ trượt|1|vinkey
# ? Tạo đặc trưng ba tiếng liên tiếp cho “tôi học tiếng Việt mỗi ngày”.
# > Với cửa sổ rộng k, chỉ số bắt đầu cuối cùng là n − k + 1. Trả dãy rỗng nếu câu ngắn hơn k.
# > Duyệt từng chỉ số, lấy đúng k tiếng và ghép bằng khoảng trắng. Dùng vapply để mỗi cửa sổ trả đúng một chuỗi.
# = Sáu tiếng sinh bốn trigram. Hai tiếng cuối một cửa sổ trở thành hai tiếng đầu cửa sổ kế tiếp.
# + Đổi k thành 4 và tìm cửa sổ chứa cả “học” lẫn “mỗi”.
bai[["005"]] <- function() {
  gram <- function(x, k) {
    stopifnot(k >= 1, k == as.integer(k))
    if (length(x) < k) return(character())
    vapply(seq_len(length(x)-k+1), function(i)
      paste(x[i:(i+k-1)], collapse = " "), "")
  }
  x <- strsplit("tôi học tiếng việt mỗi ngày", " ")[[1]]
  r <- gram(x, 3)
  stopifnot(length(r) == 4, r[2] == "học tiếng việt", !length(gram(x, 7)))
  r
}

# @ 006|Từ Quốc ngữ sang CVNSS4.0|1|CVNSS4.0
# ? Chuyển “tôi yêu tiếng việt” bằng bảng bốn cặp đã kiểm tra với converter và thử đọc ngược.
# > Lập bảng tên là chữ Quốc ngữ (CQN), giá trị là mã CVSS. Tra từng tiếng theo tên và dừng nếu có mã bị thiếu.
# > Đảo bảng con có các giá trị khác nhau, giải mã từng phần rồi ghép lại. So chuỗi với đầu vào ban đầu.
# = Mẫu này khôi phục đúng bốn tiếng. Bảng tra nhỏ chỉ dùng cho ví dụ. Bài 8 và 37 xét những mã có nhiều cách đọc.
# + Thêm cặp học → hocr rồi thay “yêu” bằng “học”. Dùng Studio để kiểm tra câu mới.
bai[["006"]] <- function() {
  ma <- c("tôi"="toiy", "yêu"="iwy", "tiếng"="tizb", "việt"="vidf")
  x <- strsplit("tôi yêu tiếng việt", " ")[[1]]
  y <- unname(ma[x])
  stopifnot(!anyNA(y), !anyDuplicated(ma))
  nguoc <- setNames(names(ma), ma)
  r <- c(cvss = paste(y, collapse = " "),
         cqn = paste(nguoc[y], collapse = " "))
  stopifnot(r[1] == "toiy iwy tizb vidf", r[2] == "tôi yêu tiếng việt")
  r
}

# @ 007|Đo dung lượng UTF-8 trước và sau đổi mã|1|B27
# ? Với cùng câu ở bài 6, số byte thay đổi bao nhiêu nếu chỉ lưu phần văn bản?
# > Chuyển cả hai chuỗi sang UTF-8 trước khi đếm byte. Đếm cả ba khoảng trắng để hai phép đo cùng quy ước.
# > Lấy hiệu chia cho số byte CQN. Nhân 100 để biểu diễn phần trăm tiết kiệm.
# = Từ 24 xuống 18 byte, giảm 25% trên mẫu. Tiêu đề tệp, bảng tra và dữ liệu phục hồi có thể làm tổng tăng.
# + Cộng 8 byte tiêu đề cho dạng CVSS rồi tính lại. Xác định khi nào lợi ích đổi dấu.
bai[["007"]] <- function() {
  x <- c(CQN = "tôi yêu tiếng việt", CVSS = "toiy iwy tizb vidf")
  n <- nchar(enc2utf8(x), type = "bytes")
  r <- c(n, giam_phan_tram = 100 * (1 - n[[2]] / n[[1]]))
  stopifnot(all(n == c(24, 18)), r[3] == 25)
  r
}

# @ 008|Một mã có hai cách đọc|1|CVNSS4.0
# ? Mã ses có đủ thông tin để phân biệt “sẽ” và “soec” không?
# > Giữ cả hai hàng ứng viên của converter 5.0.0. Lọc theo mã và đọc cột ưu tiên do phiên bản này quy định.
# > Thử phục hồi cả hai đầu vào bằng lựa chọn mặc định. Ghi rõ trường hợp nào bị thay đổi.
# = Converter chọn “sẽ”. Cách đọc “soec” vẫn thuộc tập ứng viên. Muốn giữ đúng chính tả gốc cần thông tin bổ sung.
# + Thay bảng bằng ed với hai ứng viên ề và oet. Thử đảo thứ tự hàng mà vẫn giữ đúng cờ ưu tiên.
bai[["008"]] <- function() {
  bang <- data.frame(ma = c("ses","ses"), chu = c("sẽ","soec"),
                     uu_tien = c(TRUE, FALSE))
  x <- subset(bang, ma == "ses")
  chon <- x$chu[x$uu_tien]
  r <- transform(x, doc_mac_dinh = chon, dung_goc = chu == chon)
  stopifnot(nrow(r) == 2, chon == "sẽ", sum(r$dung_goc) == 1)
  r
}

# @ 009|Biểu diễn 27 giá trị bằng ba trit|2|B27
# ? Lập ánh xạ hai chiều giữa các chỉ số 0…26 và bộ ba trit thuộc {−1, 0, 1}.
# > Tách chữ số theo trọng số 9, 3, 1. Trừ một ở mỗi cột để dời tập chữ số từ 0…2 sang −1…1.
# > Khi đọc lại, cộng một rồi nhân với cột trọng số. Kiểm tra mọi hàng và in ba mốc.
# = Chỉ số 13 có ba trit bằng 0. Đây là phép đánh số có độ lệch 13. Bảng chữ cái ứng dụng cần được quy định riêng.
# + Liệt kê bộ trit của 14, rồi tính trực tiếp tổng có trọng số trước khi bù độ lệch.
bai[["009"]] <- function() {
  d <- 0:26
  t3 <- cbind(d %/% 9, (d %% 9) %/% 3, d %% 3) - 1
  ve <- drop((t3 + 1) %*% c(9,3,1))
  r <- cbind(d, t3, ve)[c(1,14,27), ]
  stopifnot(all(ve == d), all(t3[14, ] == 0), !anyDuplicated(t3, MARGIN=1))
  r
}

# @ 010|Ghép hai phần dư trên vòng 108|2|TriNet
# ? Khôi phục chỉ số pha từ phần dư modulo 4 và 27 bằng định lý số dư Trung Hoa (CRT).
# > Số 81 dư 1 theo 4 và dư 0 theo 27. Số 28 có cặp phần dư ngược lại. Hai hệ số giúp tách vai trò từng cột.
# > Lấy 81a + 28b theo modulo 108. Duyệt đủ 108 giá trị để tìm lỗi biên hoặc trùng lặp.
# = Mọi chỉ số trở lại đúng trong vòng 108. Việc một tổ hợp có âm tiết tương ứng còn phụ thuộc vào bảng quy tắc ngôn ngữ.
# + Tìm hai chỉ số khác nhau 108 đơn vị và giải thích vì sao chúng có cùng cặp phần dư.
bai[["010"]] <- function() {
  x <- 0:107
  a <- x %% 4
  b <- x %% 27
  y <- (81*a + 28*b) %% 108
  r <- cbind(x, a, b, y)[c(1,28,82,108), ]
  stopifnot(all(x == y), length(unique(y)) == 108)
  r
}

# @ 011|Entropy của phân bố tiếng|2|Vcorplus
# ? Tính lượng thông tin trung bình trên mỗi tiếng trong câu “tôi học tôi yêu tiếng việt” khi giả sử các tiếng độc lập.
# > Đếm số lần mỗi tiếng xuất hiện và chia cho tổng. Tiếng “tôi” có xác suất 2/6, bốn tiếng khác cùng có xác suất 1/6.
# > Mỗi loại đóng góp −p log₂ p vào entropy Shannon. So với giới hạn log₂ số loại khi mọi loại đều xác suất.
# = Kết quả khoảng 2,252 bit mỗi tiếng. Phép đo bỏ qua quan hệ giữa các tiếng đứng cạnh nhau.
# + Đảo trật tự câu và so hai entropy. Dùng bigram ở bài 4 để tìm thông tin đã mất.
bai[["011"]] <- function() {
  x <- strsplit("tôi học tôi yêu tiếng việt"," ")[[1]]
  p <- as.numeric(prop.table(table(x)))
  r <- c(bit = -sum(p*log2(p)), tran = log2(length(p)))
  stopifnot(abs(r[1]-2.251629) < 1e-6, r[1] < r[2])
  r
}

# @ 012|Entropy theo ký tự CVSS|2|CVNSS4.0
# ? Khoảng trắng tác động thế nào đến phân bố ký tự của “toiy iwy tizb vidf”?
# > Tách chuỗi mã thành từng ký tự. Tính xác suất thực nghiệm trên toàn chuỗi rồi tính lại sau khi loại khoảng trắng.
# > Dùng cùng cơ số 2 và báo cáo hai giá trị theo bit trên ký tự. Ghi rõ mẫu số tương ứng.
# = Giữ khoảng trắng cho khoảng 3,239 bit mỗi ký tự. Để so với bài 11 cần đưa về cùng một đơn vị hoặc cùng tổng thông tin ước lượng.
# + Dùng chuỗi Quốc ngữ tương ứng và so cả số điểm mã lẫn số byte UTF-8.
bai[["012"]] <- function() {
  x <- strsplit("toiy iwy tizb vidf", "", fixed = TRUE)[[1]]
  H <- function(z) {
    p <- as.numeric(prop.table(table(z)))
    -sum(p * log2(p))
  }
  r <- c(co_cach = H(x), bo_cach = H(x[x != " "]))
  stopifnot(length(x) == 18, abs(r[1]-3.239098) < 1e-6)
  r
}

# @ 013|Tích vô hướng và tích ma trận trit|1|TritCore
# ? Hai dãy trit có tích vô hướng bằng 0 thì tích hai ma trận tạo từ chúng có bằng 0 không?
# > Nhân theo vị trí rồi cộng để đo tích vô hướng. Đóng gói lại mỗi dãy thành ma trận hai hàng theo thứ tự cột của R.
# > Dùng %*% cho tích hàng với cột. Tự nhân hàng đầu của A với cột đầu của B để kiểm tra.
# = Hai hạng tử −1 và 1 triệt tiêu trong tích vô hướng. Ô đầu của tích ma trận vẫn bằng −2 vì cách ghép chỉ số khác.
# + Thử byrow = TRUE ở cả hai ma trận và tìm ô thay đổi.
bai[["013"]] <- function() {
  a <- c(1,0,-1,1)
  b <- c(-1,1,0,1)
  A <- matrix(a, 2)
  B <- matrix(b, 2)
  r <- list(vo_huong = sum(a*b), tich = A %*% B)
  stopifnot(r$vo_huong == 0, r$tich[1,1] == -2)
  r
}

# @ 014|Lượng tử hóa trọng số về ba mức|2|TritCore
# ? Nén năm trọng số thành trit và một hệ số tỉ lệ. Mất bao nhiêu độ chính xác theo MSE?
# > Đặt ngưỡng 0,3. Giữ dấu của phần tử đủ lớn và đặt các phần tử còn lại về 0.
# > Với dấu đã cố định, lấy trung bình trị tuyệt đối trên các vị trí giữ lại để tối thiểu hóa tổng bình phương sai số. Nhân trở lại và đo sai số.
# = Hai trọng số khác 0 dùng chung tỉ lệ 0,85. MSE bằng 0,011 trên năm trọng số, chưa đo tác động đến dự đoán tiếng Việt.
# + Quét ngưỡng từ 0 đến 1 theo bước 0,1. Tìm mức có sai số thấp nhất và số phần tử 0 đi kèm.
bai[["014"]] <- function() {
  w <- c(-.9,-.1,0,.2,.8)
  q <- ifelse(abs(w) >= .3, sign(w), 0)
  s <- if (any(q != 0)) mean(abs(w[q != 0])) else 0
  r <- list(trit=q, ti_le=s, mse=mean((w-s*q)^2))
  stopifnot(all(q %in% -1:1), abs(r$mse-.011) < 1e-12)
  r
}

# @ 015|Học ma trận chuyển Markov|2|kifa
# ? Từ sáu câu ngắn, hãy ước lượng xác suất tiếng tiếp theo sau “học”.
# > Khởi tạo mỗi ô đếm bằng 1 để làm trơn Laplace. Cộng một cho từng cặp kề nhau trong từng câu, giữ riêng ranh giới câu.
# > Chia mỗi hàng cho tổng của nó. Chọn hai cột “toán” và “tiếng” trong hàng “học” để diễn giải.
# = Có chín loại tiếng và ba lần “học” có tiếng theo sau. Xác suất “toán” là (2 + 1)/(3 + 9), còn “tiếng” là 2/12.
# + Đổi số đếm khởi tạo thành 0,1. Hàng của một tiếng chỉ đứng cuối câu có dạng gì?
bai[["015"]] <- function() {
  van <- c("tôi yêu tiếng việt","tôi học tiếng việt","tôi học toán",
           "em yêu tiếng việt","em học toán","đọc sách tiếng việt")
  xs <- strsplit(van, " ")
  v <- unique(unlist(xs))
  m <- matrix(1, length(v), length(v), dimnames=list(v,v))
  for (x in xs) for (i in seq_len(length(x)-1))
    m[x[i],x[i+1]] <- m[x[i],x[i+1]] + 1
  p <- m / rowSums(m)
  r <- p["học",c("toán","tiếng")]
  stopifnot(max(abs(rowSums(p)-1)) < 1e-12, r[1] == .25)
  r
}

# @ 016|Gợi ý tiếng kế tiếp cho bộ gõ|1|vinkey
# ? Sau “tôi”, bộ gõ nên đưa hai gợi ý nào từ bảng đếm của bài 15?
# > Lấy riêng hàng “tôi” trước khi làm trơn. Điền số 0 cho bảy khả năng chưa từng theo sau “tôi”.
# > Cộng một cho mỗi khả năng rồi chia cho tổng mới. Sắp giảm dần, lấy hai phần tử đầu mà vẫn giữ tên.
# = “học” đứng đầu với 0,25. Hai gợi ý chỉ bao phủ 5/12 khối lượng xác suất nên cần cân nhắc trước khi tự điền.
# + Thêm một lần “tôi yêu”, tìm trường hợp đồng hạng và đề xuất cách xử lý.
bai[["016"]] <- function() {
  dem <- c("học"=2,"yêu"=1,"em"=0,"sách"=0,"tiếng"=0,
           "toán"=0,"tôi"=0,"việt"=0,"đọc"=0)
  p <- (dem + 1) / sum(dem + 1)
  r <- head(sort(p, decreasing=TRUE), 2)
  stopifnot(names(r)[1] == "học", abs(sum(r)-5/12) < 1e-10)
  r
}

# @ 017|Viterbi khôi phục chuỗi trit nhiễu|3|kifa
# ? Cảm biến gửi dãy −1, −1, 0, −1, −1. Với giả thiết trạng thái ít đổi, chuỗi ẩn nào có xác suất lớn nhất?
# > Dùng ba trạng thái. Ở mỗi bước, cộng log xác suất chuyển với điểm tốt nhất trước đó rồi cộng log xác suất phát quan sát. Lưu lại vị trí cực đại.
# > Chọn trạng thái cuối tốt nhất và lần ngược theo bảng truy vết. Trừ 2 để đổi chỉ số R thành trit.
# = Đường tốt nhất giữ −1 ở cả năm bước. Một quan sát 0 chưa bù được chi phí đổi trạng thái hai lần trong mô hình này.
# + Đổi hai quan sát giữa thành 0 rồi giảm xác suất ở lại. Nhớ chuẩn hóa lại từng hàng.
bai[["017"]] <- function() {
  obs <- c(-1,-1,0,-1,-1) + 2
  A <- matrix(.1,3,3)
  diag(A) <- .8
  B <- rbind(c(.85,.1,.05), c(.1,.8,.1), c(.05,.1,.85))
  n <- length(obs)
  d <- back <- matrix(0,n,3)
  d[1,] <- log(B[,obs[1]]/3)
  for (i in 2:n) for (j in 1:3) {
    z <- d[i-1,] + log(A[,j])
    d[i,j] <- max(z) + log(B[j,obs[i]])
    back[i,j] <- which.max(z)
  }
  s <- integer(n)
  s[n] <- which.max(d[n,])
  for (i in n:2) s[i-1] <- back[i,s[i]]
  r <- list(trit=s-2, log_diem=max(d[n,]))
  stopifnot(all(r$trit == -1), abs(r$log_diem+4.943847) < 1e-6)
  r
}

# @ 018|Perplexity của mô hình bigram|2|Student
# ? Mô hình bài 15 gán độ bất ngờ bao nhiêu cho “tôi học toán” khi đã biết tiếng đầu?
# > Lấy hai cặp “tôi học” và “học toán”. Mỗi cặp xuất hiện hai lần trên ba lượt có tiếng kế tiếp, với từ vựng chín loại.
# > Làm trơn cộng một rồi lấy hàm mũ của trung bình các giá trị −ln(p). Mẫu số là hai lần dự đoán.
# = Cả hai xác suất đều là 1/4 nên perplexity bằng 4. Câu này đã có trong tập học, cần tập riêng khi so sánh mô hình.
# + Đổi đích thành “tôi học tiếng”, thay số đếm thứ hai và dự đoán chiều thay đổi của perplexity.
bai[["018"]] <- function() {
  cap <- c("tôi học"=2,"học toán"=2)
  tong <- c(3,3)
  p <- (cap + 1)/(tong + 9)
  r <- exp(-mean(log(p)))
  stopifnot(abs(r-4) < 1e-10)
  r
}

# @ 019|Cosine giữa hai câu tiếng Việt|1|llmpdf
# ? “Tôi yêu tiếng Việt” gần “Em yêu tiếng Việt” đến mức nào nếu chỉ dùng số lần xuất hiện?
# > Lập một từ vựng chung và đếm hai câu trên cùng trật tự cột. Ba trong bốn tiếng của mỗi câu trùng nhau.
# > Chia tích vô hướng cho tích hai độ dài Euclid. Quy ước trả 0 nếu một vectơ có độ dài 0.
# = Cosine bằng 3/4. Đảo trật tự vẫn cho điểm cũ vì biểu diễn túi tiếng mất vị trí.
# + So sánh “tôi yêu em” với “em yêu tôi”. Thêm bigram để làm điểm số nhạy với trật tự.
bai[["019"]] <- function() {
  x <- strsplit(c("tôi yêu tiếng việt","em yêu tiếng việt")," ")
  v <- unique(unlist(x))
  m <- vapply(x, function(z) tabulate(match(z,v),length(v)), integer(length(v)))
  den <- prod(sqrt(colSums(m^2)))
  r <- if (den > 0) sum(m[,1] * m[,2]) / den else 0
  stopifnot(r == .75)
  r
}

# @ 020|Từ ngoài từ vựng và độ phủ|1|Tokenizer
# ? Đo độ phủ của từ điển tiếng Việt trên câu pha tiếng Anh “tôi học robotics”.
# > Đánh dấu mỗi lượt tiếng theo việc có mặt trong từ vựng hay không. Trung bình các cờ logic cho độ phủ theo lượt.
# > Trích các phần tử bị thiếu và khử trùng để lập danh sách OOV cho nhóm cập nhật từ điển.
# = Độ phủ bằng 2/3 và có một mục OOV. Lặp lại “robotics” sẽ giảm độ phủ theo lượt dù danh sách OOV giữ nguyên.
# + So sánh ba phương án giữ nguyên, gán UNK và tách ký tự cho “robotics”.
bai[["020"]] <- function() {
  v <- c("tôi","yêu","tiếng","việt","học","toán","em","đọc","sách")
  x <- strsplit("tôi học robotics", " ")[[1]]
  ok <- x %in% v
  r <- list(do_phu=mean(ok), OOV=unique(x[!ok]))
  stopifnot(r$do_phu == 2/3, identical(r$OOV,"robotics"))
  r
}

# @ 021|SER khi bản chép thiếu tiếng|2|BoxSpeech
# ? Bản chép “tôi yêu việt” thiếu bao nhiêu tiếng so với “tôi yêu tiếng việt”? Tính tỉ lệ lỗi theo tiếng (SER).
# > Lập bảng khoảng cách giữa các tiền tố. Hàng và cột đầu là chi phí chèn hoặc xóa khi một bên rỗng.
# > Mỗi ô lấy nhỏ nhất trong xóa, chèn và thay. Chia ô cuối cho số tiếng tham chiếu, kể cả tiếng bị mất.
# = Xóa “tiếng” tốn một phép nên SER bằng 1/4. Trong bài này S chỉ âm tiết, ở tài liệu khác S có thể chỉ câu.
# + Thử thêm “rất” vào đầu bản chép. So sánh khoảng cách chỉnh sửa với cách đếm sai theo vị trí.
bai[["021"]] <- function() {
  a <- c("tôi","yêu","tiếng","việt")
  b <- c("tôi","yêu","việt")
  d <- outer(0:length(a), 0:length(b), "+")
  for (i in seq_along(a)) for (j in seq_along(b))
    d[i+1,j+1] <- min(d[i,j+1]+1, d[i+1,j]+1, d[i,j]+(a[i]!=b[j]))
  r <- d[length(a)+1,length(b)+1] / length(a)
  stopifnot(r == .25)
  r
}

# @ 022|CER và lỗi mất dấu|1|BoxSpeech
# ? Một hệ thống nhận dạng viết “yeu” thay cho “yêu”. Tỉ lệ lỗi ký tự (CER) của cả câu bằng bao nhiêu?
# > Dùng hai chuỗi Unicode dựng sẵn cùng dạng. Tính khoảng cách Levenshtein theo ký tự với adist, giữ cả khoảng trắng.
# > Chia số phép sửa cho số điểm mã tham chiếu. Kiểm tra độ dài bằng nchar thay vì số byte lưu trữ.
# = Chỉ có một lần thay ê thành e trong 18 ký tự. Nếu một bản dùng dấu tổ hợp cần thống nhất chuẩn Unicode trước khi chấm.
# + Tính lại sau khi bỏ khoảng trắng ở cả hai chuỗi. Vì sao mẫu số mới làm tỉ lệ tăng?
bai[["022"]] <- function() {
  a <- "tôi yêu tiếng việt"
  b <- "tôi yeu tiếng việt"
  loi <- as.numeric(adist(a,b,useBytes=FALSE))
  r <- c(loi=loi, CER=loi/nchar(a))
  stopifnot(loi == 1, r[2] == 1/18)
  r
}

# @ 023|Precision, recall và F1 cho nhãn|1|Vcorplus
# ? Bộ gán nhãn phát hiện tên riêng trên bốn vị trí. Tính độ chính xác dương, độ bao phủ và F1 theo vị trí.
# > Đếm từng vị trí đúng dương (TP), báo thừa (FP) và bỏ sót (FN). Các vị trí đúng âm không đi vào ba đại lượng này.
# > Chia TP cho số báo dương để có precision, cho số dương thật để có recall. F1 là trung bình điều hòa của hai tỉ lệ.
# = TP bằng 2 và FP, FN cùng bằng 1 nên ba chỉ số trùng nhau. Bài 58 sẽ chấm cả biên thực thể.
# + Đổi dự đoán cuối sang FALSE. Tỉ lệ nào thay đổi còn tỉ lệ nào giữ nguyên?
bai[["023"]] <- function() {
  that <- c(TRUE,TRUE,TRUE,FALSE)
  doan <- c(TRUE,TRUE,FALSE,TRUE)
  tp <- sum(that & doan)
  fp <- sum(!that & doan)
  fn <- sum(that & !doan)
  r <- c(P=tp/(tp+fp), R=tp/(tp+fn), F1=2*tp/(2*tp+fp+fn))
  stopifnot(all(r == 2/3))
  r
}

# @ 024|Softmax ổn định và cross-entropy|2|Student
# ? Mô hình cho ba điểm thô ứng với học, yêu, đọc. Xác suất và tổn thất của nhãn “học” là bao nhiêu?
# > Trừ điểm lớn nhất trước khi lấy hàm mũ. Nhân cả tử và mẫu với cùng một hệ số giữ nguyên xác suất và hạn chế tràn số.
# > Chuẩn hóa theo tổng. Với nhãn đúng duy nhất, cross-entropy là âm log tự nhiên của xác suất nhãn đó.
# = “học” có xác suất khoảng 0,705 và mất mát khoảng 0,349 nat. Điểm tuyệt đối lớn chưa chắc làm dự đoán tự tin hơn.
# + Cộng 1000 vào cả ba điểm rồi so với cách tính exp trực tiếp.
bai[["024"]] <- function() {
  z <- c("học"=2,"yêu"=1,"đọc"=-1)
  sm <- function(z) {
    w <- exp(z - max(z))
    w / sum(w)
  }
  p <- sm(z)
  r <- list(xac_suat=p, loss=-log(p[["học"]]))
  stopifnot(abs(sum(p)-1)<1e-12, all.equal(p,sm(z+1000)), abs(r$loss-.3490122)<1e-6)
  r
}

# @ 025|Truy xuất đoạn văn cho RAG|2|llmpdf
# ? Với truy vấn “học toán”, chọn hai câu thích hợp nhất trong sáu câu mẫu để chuyển sang bước trả lời.
# > Đưa truy vấn và mỗi câu về vectơ số lần xuất hiện trên cùng từ vựng. Chuẩn hóa độ dài bằng cosine để câu dài không tự được ưu tiên.
# > Xếp theo điểm giảm dần và lấy thứ tự tài liệu làm tiêu chí phụ khi bằng điểm. Giữ ID để truy lại nguồn.
# = Hai câu đều chứa cả “học” lẫn “toán” nên đồng hạng khoảng 0,816. Truy xuất tốt chưa đảm bảo câu trả lời được nguồn chứng minh.
# + Thử “toán học” và tìm lí do vì sao kết quả không đổi. Thêm trọng số cho cụm đúng thứ tự.
bai[["025"]] <- function() {
  docs <- c("tôi yêu tiếng việt","tôi học tiếng việt","tôi học toán",
            "em yêu tiếng việt","em học toán","đọc sách tiếng việt")
  xs <- strsplit(c("học toán",docs), " ")
  v <- unique(unlist(xs))
  dem <- function(x) tabulate(match(x,v),length(v))
  q <- dem(xs[[1]])
  diem <- vapply(xs[-1], function(x) {
    d <- dem(x)
    sum(q*d)/sqrt(sum(q*q)*sum(d*d))
  }, 0)
  id <- head(order(-diem, seq_along(docs)), 2)
  r <- data.frame(id, cau=docs[id], diem=diem[id])
  stopifnot(all(id == c(3,5)), abs(r$diem[1]-sqrt(2/3)) < 1e-10)
  r
}

# @ 026|Điểm Brier cho dự đoán có dấu|2|vinkey
# ? Bộ gõ báo xác suất đúng cho bốn gợi ý khôi phục dấu. So sánh sai số xác suất với độ đúng ở ngưỡng 0,5.
# > Mã hóa phản hồi đúng thành 1, sai thành 0. Bình phương từng chênh lệch giữa xác suất và phản hồi.
# > Lấy trung bình bốn sai số để có Brier nhị phân. So ngưỡng để tính accuracy và tìm gợi ý chịu phạt nhiều nhất.
# = Gợi ý thứ hai sai với xác suất dự báo 0,8, đóng góp 0,64. Bốn mẫu còn quá ít để kết luận mô hình đã hiệu chỉnh tốt.
# + Giảm 0,8 xuống 0,6 rồi tính lại. Vì sao accuracy giữ nguyên trong khi Brier giảm?
bai[["026"]] <- function() {
  p <- c(.9,.8,.3,.1)
  y <- c(1,0,1,0)
  e <- (p-y)^2
  r <- c(Brier=mean(e), accuracy=mean((p>=.5)==y), phat_lon=which.max(e))
  stopifnot(abs(r[1]-.2875)<1e-12, r[2]==.5, r[3]==2)
  r
}

# @ 027|Hồi quy khối lượng gán nhãn|2|Vcorplus
# ? Nhóm sinh viên gán nhãn câu mô tả công trình trong bốn ca. Ước tính số câu xử lý ở ca thứ năm.
# > Khớp mô hình y = a + bx với x là số thứ tự ca và y là số câu. Hệ số b biểu diễn chênh lệch dự kiến giữa hai ca liên tiếp.
# > Dùng predict với ca bằng 5 rồi đối chiếu với phép thế tay 9 + 3 × 5.
# = Dãy giả lập tuyến tính hoàn hảo cho 24 câu. Ngoại suy có thể sai nếu ca mới chứa câu khó hơn hoặc thời lượng khác.
# + Thay 21 bằng 17 và tính sai số dự đoán nếu ca thứ năm thực tế hoàn thành 19 câu.
bai[["027"]] <- function() {
  d <- data.frame(ca=1:4, cau=c(12,15,18,21))
  fit <- lm(cau ~ ca, data=d)
  r <- c(coef(fit), ca_5=unname(predict(fit, data.frame(ca=5))))
  stopifnot(abs(r[3]-24)<1e-9, abs(r[2]-3)<1e-9)
  r
}

# @ 028|Khoảng tin cậy cho độ trễ|2|ViOS
# ? Ước lượng khoảng tin cậy 95% cho thời gian trung bình tách một câu bằng sáu phép đo minh họa tính theo ms.
# > Tính trung bình và sai số chuẩn s/√n. Giả thiết các lần đo độc lập và phân bố độ trễ gần chuẩn.
# > Lấy phân vị 97,5% của phân bố t với n − 1 bậc tự do. Cộng và trừ biên sai số ở hai phía.
# = Khoảng xấp xỉ 19,40 đến 23,93 ms mô tả ước lượng trung bình. Một lần chạy riêng có thể vượt giới hạn này.
# + Thêm lần chạy khởi động 90 ms và mô tả ảnh hưởng. Nên báo cáo thời gian khởi động như thế nào?
bai[["028"]] <- function() {
  x <- c(20,22,21,19,23,25)
  n <- length(x)
  bien <- qt(.975,n-1)*sd(x)/sqrt(n)
  r <- c(trung_binh=mean(x), duoi=mean(x)-bien, tren=mean(x)+bien)
  stopifnot(max(abs(r[2:3]-t.test(x)$conf.int)) < 1e-9)
  r
}

# @ 029|Kiểm định liên hệ giữa nguồn và lỗi|2|NLP2026
# ? Trên hai nhóm câu độc lập, tần suất lỗi dấu có liên hệ với nguồn báo hay hội thoại không?
# > Xếp hai nguồn thành hàng, đúng và lỗi thành cột. Nếu độc lập, số kỳ vọng bằng tổng hàng nhân tổng cột chia tổng chung.
# > Kiểm tra tần số kỳ vọng rồi tính χ² Pearson không hiệu chỉnh liên tục. Đối chiếu với phân bố χ² một bậc tự do.
# = p xấp xỉ 0,00063 trên bảng giả lập. Dữ liệu gợi ý có liên hệ. Khác biệt độ dài hoặc chủ đề cũng có thể góp phần.
# + Tính tỉ lệ lỗi từng hàng. Nếu cùng một câu được chấm bởi hai mô hình, vì sao cần kiểm định ghép cặp?
bai[["029"]] <- function() {
  m <- rbind(bao=c(dung=20,loi=5), hoi_thoai=c(dung=8,loi=17))
  ky_vong <- outer(rowSums(m),colSums(m))/sum(m)
  chi <- sum((m-ky_vong)^2/ky_vong)
  r <- c(chi2=chi, p=pchisq(chi,df=1,lower.tail=FALSE))
  stopifnot(min(ky_vong)>=5, abs(chi-11.68831)<1e-5, r[2]<.001)
  r
}

# @ 030|Benchmark độ trễ LLM và LLS|1|Student
# ? So sánh độ trễ hai mô hình trên năm câu tương ứng bằng số đo giả lập.
# > Lấy trung vị mỗi dãy theo mili giây để giảm tác động của giá trị cực đoan. Chia trung vị gốc cho trung vị ứng viên.
# > Tính thêm chênh lệch theo từng cặp câu. Trung vị chênh lệch và hiệu hai trung vị là hai phép thống kê riêng.
# = Trung vị giảm từ 14 xuống 11 ms, tỉ số khoảng 1,27. Muốn đo trên máy thật cần cố định cấu hình, đầu vào và quy tắc dừng.
# + Thêm một cặp có thời gian rất lớn. So sánh ảnh hưởng lên trung bình, trung vị và phân vị 95%.
bai[["030"]] <- function() {
  goc <- c(12,14,13,16,15)
  moi <- c(10,11,11,13,12)
  r <- c(goc_ms=median(goc), moi_ms=median(moi),
         ti_so=median(goc)/median(moi), tiet_kiem_ms=median(goc-moi))
  stopifnot(r[1]==14, r[2]==11, all(moi<goc))
  r
}

# @ 031|Một chữ, hai cách biểu diễn Unicode|1|thuattoanlong
# ? Vì sao hai chuỗi nhìn giống “ế” có thể tạo hai mục từ điển?
# > Dựng một chuỗi bằng điểm mã U+1EBF và chuỗi kia bằng e, dấu mũ, dấu sắc. Đếm điểm mã và byte UTF-8 của từng chuỗi.
# > In mã U+ bằng utf8ToInt để tìm khác biệt ẩn. So các dãy số nguyên trước khi quyết định gom mục.
# = Chuỗi thứ hai gồm ba điểm mã. Khi làm dữ liệu thật có thể dùng stringi::stri_trans_nfc, đồng thời giữ bản gốc để truy vết.
# + Dựng “ắ” theo hai cách rồi so nchar với số cụm chữ nhìn thấy.
bai[["031"]] <- function() {
  x <- c("\u1ebf", "e\u0302\u0301")
  ma <- function(s) paste(sprintf("U+%04X",utf8ToInt(s)),collapse=" ")
  r <- data.frame(chu=x, diem=nchar(x), byte=nchar(enc2utf8(x),"bytes"),
                  day=vapply(x,ma,"",USE.NAMES=FALSE))
  stopifnot(all(r$diem == c(1,3)), all(r$byte == c(3,5)))
  r
}

# @ 032|Bỏ dấu có kiểm soát và đếm trùng|1|thuattoanlong
# ? Trong bộ sáu tiếng có âm chính a, khóa tìm kiếm không dấu làm mất phân biệt nào?
# > Tạo bảng thay thế nhỏ bằng chartr cho sáu thanh trên a và chữ đ. Chỉ áp dụng trên chữ thường dựng sẵn trong mẫu.
# > Nhóm chỉ số theo khóa mới, trả về toàn bộ dạng gốc và tính số loại bị gộp.
# = Sáu dạng của “ma” cùng chia sẻ một khóa. Khóa không dấu phù hợp để tìm ứng viên trước khi xét ngữ cảnh.
# + Thêm “mã số” và “má số”. Mở rộng bảng cho ô và ố trước khi so sánh.
bai[["032"]] <- function() {
  x <- c("ma","mà","má","mả","mã","mạ","đá")
  k <- chartr("àáảãạđ","aaaaad",x)
  r <- list(nhom_ma=x[k=="ma"], so_loai_mat=length(unique(x))-length(unique(k)))
  stopifnot(length(r$nhom_ma)==6, r$so_loai_mat==5, k[7]=="da")
  r
}

# @ 033|Phân biệt dấu thanh với dấu chữ|2|bila-g2p
# ? Tách phần nguyên âm và thanh của dãy “a, á, ă, ắ, â, ấ” mà vẫn giữ khác biệt ă và â.
# > Tạo ma trận với mỗi hàng là một chữ nguyên âm và mỗi cột là một thanh. Xác định tọa độ bằng match và arrayInd.
# > Lấy tên hàng làm nguyên âm và tên cột làm thanh. Dùng chính tọa độ để ghép ngược và kiểm tra.
# = Cả ắ và ấ mang thanh sắc nhưng khác hàng nguyên âm. Bảng mẫu chỉ bao phủ ba nguyên âm và hai thanh.
# + Thêm thanh huyền với à, ằ, ầ. Kiểm tra cách thông báo khi gặp ặ ngoài bảng.
bai[["033"]] <- function() {
  m <- rbind("a"=c("a","á"),"ă"=c("ă","ắ"),"â"=c("â","ấ"))
  colnames(m) <- c("ngang","sắc")
  x <- c("a","á","ă","ắ","â","ấ")
  ij <- arrayInd(match(x,m),dim(m))
  stopifnot(!anyNA(ij))
  r <- data.frame(chu=x, am=rownames(m)[ij[,1]], thanh=colnames(m)[ij[,2]])
  stopifnot(all(m[ij]==x), r$am[4]=="ă", r$thanh[6]=="sắc")
  r
}

# @ 034|Chuẩn hóa vị trí dấu và giữ bản gốc|2|CVNSS4.0
# ? Bộ chuyển đổi đọc oal thành “òa”. Làm sao biết tài liệu nào đã viết “oà”?
# > Lập bản ghi gồm chỉ số, nguyên văn, mã và kết quả mặc định đã kiểm tra bằng converter. So từng cặp theo đúng vị trí.
# > Chỉ lưu phần ngoại lệ gồm vị trí và chuỗi cũ. Dùng ngoại lệ để phục hồi sau khi giải mã.
# = Cách đặt dấu khác nhau vẫn có thể có cùng mã. Chuẩn hóa Unicode NFC riêng lẻ cũng không chuyển dấu từ nguyên âm này sang nguyên âm khác.
# + Đảo thứ tự bản ghi trước khi phục hồi. Thử dùng ID ổn định thay cho số dòng.
bai[["034"]] <- function() {
  x <- c("oà","òa","học")
  ma <- c("oal","oal","hocr")
  doc <- c("òa","òa","học")
  i <- which(x != doc)
  sua <- data.frame(vi_tri=i, ma=ma[i], goc=x[i])
  ve <- doc
  ve[sua$vi_tri] <- sua$goc
  r <- list(ngoai_le=sua, khoi_phuc=ve)
  stopifnot(identical(ve,x), length(i)==1, i==1)
  r
}

# @ 035|Mã UTF-8 sang HEX và trở lại|1|ViOS
# ? Truyền chữ “Việt” qua kênh chỉ chấp nhận ký tự HEX rồi phục hồi đầy đủ dấu.
# > Tách chuỗi UTF-8 thành byte thô. Mỗi byte dùng đúng hai ký tự HEX, kể cả khi chữ số đầu bằng 0.
# > Cắt từng cặp, đọc theo cơ số 16 rồi ghép lại thành chuỗi UTF-8. So cả dãy byte gốc để phát hiện sai khác.
# = Bốn điểm mã chiếm sáu byte và cần 12 ký tự HEX. Biểu diễn HEX công khai nội dung cho người biết quy tắc.
# + Thử chuỗi có khoảng trắng và kiểm tra điều kiện độ dài chẵn trước khi đọc.
bai[["035"]] <- function() {
  x <- enc2utf8("Việt")
  hex <- paste(sprintf("%02X", as.integer(charToRaw(x))), collapse="")
  stopifnot(nchar(hex) %% 2 == 0, grepl("^[0-9A-F]+$",hex))
  pos <- seq(1,nchar(hex),by=2)
  y <- rawToChar(as.raw(strtoi(substring(hex,pos,pos+1),16)))
  Encoding(y) <- "UTF-8"
  r <- c(HEX=hex, chu=y)
  stopifnot(identical(charToRaw(y),charToRaw(x)), nchar(hex)==12)
  r
}

# @ 036|Kiểm kê năm mã ngắn bị trùng|2|CVNSS4.0
# ? Với ed, es, od, of, os, xây dựng bảng kiểm tra giải mã có giữ đủ các cách đọc hay không.
# > Mỗi dòng lưu mã, lựa chọn mặc định và lựa chọn còn lại của converter 5.0.0. Đếm số ứng viên khác nhau trên từng dòng.
# > Đếm số mã có từ hai ứng viên trở lên. Từ chối bảng có mã trùng dòng hoặc lựa chọn bị ghi đè.
# = Năm mã trong bảng có mười cách đọc. Đây là nhóm va chạm ngắn trọng yếu của phiên bản, trong tổng kiểm kê 56 nhóm mơ hồ.
# + Tạo thử một hàng có hai cột giống nhau. Xác định kiểm tra nào phát hiện mất ứng viên.
bai[["036"]] <- function() {
  d <- data.frame(ma=c("ed","es","od","of","os"),
                  mac_dinh=c("ề","ẽ","ồ","ộ","õ"),
                  con_lai=c("oet","oec","oat","oap","oac"))
  d$n <- apply(d[,2:3],1,function(x) length(unique(x)))
  r <- d
  stopifnot(sum(d$n>1)==5, sum(d$n)==10, !anyDuplicated(d$ma))
  r
}

# @ 037|Phục hồi có chọn lọc cho mã ed|2|B27
# ? Gửi chuỗi “ề oet ề” bằng ba mã ed. Cần lưu thêm thông tin ở những vị trí nào?
# > Đối chiếu mỗi tiếng với hai cách đọc của ed. Lấy “ề” làm mặc định theo converter, đánh dấu vị trí cần chọn “oet”.
# > Khởi tạo chuỗi toàn mặc định, thay đúng các vị trí đã đánh dấu rồi so với bản gốc.
# = Chỉ vị trí 2 cần ngoại lệ trong mẫu. Với dữ liệu lớn cần tính chi phí lưu vị trí, số ứng viên và phiên bản bảng.
# + Thử chuỗi toàn “oet” rồi so lưu danh sách chỉ số với mặt nạ một bit mỗi vị trí.
bai[["037"]] <- function() {
  x <- c("ề","oet","ề")
  ma <- c("ề"="ed","oet"="ed")
  y <- unname(ma[x])
  stopifnot(all(y=="ed"))
  phu <- which(x=="oet")
  ve <- rep("ề",length(y))
  ve[phu] <- "oet"
  r <- list(ma=y, vi_tri_phu=phu, goc=ve)
  stopifnot(identical(ve,x), identical(phu,2L))
  r
}

# @ 038|Hoán vị trit và phép nghịch đảo|2|TritCore
# ? Một khung gồm sáu trit được đổi thứ tự cột. Khôi phục khung ban đầu khi biết hoán vị.
# > Kiểm tra p là hoán vị đủ các chỉ số từ 1 đến 6. Đọc dữ liệu theo thứ tự p để tạo khung gửi.
# > Dùng order(p) lấy vị trí của từng chỉ số cũ trong dãy mới. Lập lại thứ tự và so với khung ban đầu.
# = Hoán vị giữ nguyên số lượng của từng loại trit. Người biết p đọc ngược được nên bước này chỉ đổi bố trí dữ liệu.
# + Thay một chỉ số trong p bằng chỉ số lặp và giải thích vì sao cần kiểm tra trước khi gửi.
bai[["038"]] <- function() {
  x <- c(-1,0,1,1,-1,0)
  p <- c(3,6,1,5,2,4)
  stopifnot(identical(sort(p),as.numeric(seq_along(x))))
  gui <- x[p]
  ve <- gui[order(p)]
  r <- rbind(goc=x, gui=gui, nhan=ve)
  stopifnot(identical(x,ve), identical(sort(x),sort(gui)))
  r
}

# @ 039|Đóng gói năm trit trong một byte|2|B27
# ? Vì sao năm trit vừa một byte và làm thế nào loại các giá trị không hợp lệ?
# > Dời trit lên 0…2 rồi nhân với lũy thừa giảm dần của 3. Năm chữ số có 3⁵ = 243 tổ hợp.
# > Dùng chia lấy phần nguyên và modulo để lấy lại từng chữ số. Chỉ chấp nhận số nguyên trong 0…242.
# = Có 13 giá trị byte chưa gán. Trật tự chữ số do bài này quy ước, cần đối chiếu đặc tả trước khi đọc tệp B27.
# + Duyệt 243 mã hợp lệ để kiểm tra hai chiều. Sáu trit cần tối thiểu bao nhiêu bit?
bai[["039"]] <- function() {
  x <- c(1,0,-1,1,-1)
  w <- 3^(4:0)
  b <- sum((x+1)*w)
  hop_le <- function(z) is.finite(z) & z==floor(z) & z>=0 & z<3^5
  stopifnot(hop_le(b))
  ve <- (b %/% w) %% 3 - 1
  r <- list(byte=b, trit=ve, du=sum(!hop_le(0:255)))
  stopifnot(identical(ve,x), r$du==13, !hop_le(243))
  r
}

# @ 040|Từ mã CVSS đến tín hiệu tam phân|3|Tokenizer
# ? Chuyển từng chữ trong mã tizb của “tiếng” thành ba trit rồi đọc ngược đúng thứ tự.
# > Quy ước riêng cho bài học gồm a…z và khoảng trắng tương ứng chỉ số 0…26. Tách chỉ số thành ba cột rồi trừ 1.
# > Chuyển vị trước khi trải phẳng vì R đọc theo cột. Gom lại theo hàng, cộng 1 và nhân trọng số để tìm ký hiệu.
# = Bốn ký hiệu tạo 12 trit. Đây là bảng chữ cái minh họa, cần biết bảng thực tế và quy ước khung khi trao đổi với ứng dụng khác.
# + Mã hóa “tizb vidf” có khoảng trắng. Thử bỏ phép chuyển vị và tìm vị trí bị sai đầu tiên.
bai[["040"]] <- function() {
  abc <- c(letters," ")
  x <- "tizb"
  d <- match(strsplit(x,"")[[1]],abc)-1
  stopifnot(!anyNA(d))
  m <- cbind(d %/% 9,(d %% 9) %/% 3,d %% 3)-1
  song <- as.vector(t(m))
  doc <- matrix(song,ncol=3,byrow=TRUE)
  id <- drop((doc+1) %*% c(9,3,1))
  r <- list(trit=song, ma=paste(abc[id+1],collapse=""))
  stopifnot(r$ma==x, length(song)==12)
  r
}

# @ 041|Tách câu có viết tắt và số thập phân|2|Tokenizer
# ? Tách “TS. An đo 3.5 m. Mai đo lại!” thành hai câu mà vẫn giữ TS. và 3.5.
# > Che tạm dấu chấm ở chữ viết tắt đã biết bằng ký hiệu chưa có trong văn bản. Dấu chấm thập phân đứng trước chữ số nên không thỏa điều kiện theo sau là khoảng trắng.
# > Tách sau dấu kết câu đi kèm khoảng trắng rồi phục hồi dấu chấm. Giữ dấu câu để truy nguyên.
# = Quy tắc giải quyết được mẫu nhờ biết trước TS. Dữ liệu có tên tổ chức, ngoặc kép và viết tắt mới sẽ cần thêm ngữ cảnh.
# + Thêm “PGS. Lan tới.”, mở rộng danh sách viết tắt và kiểm tra chuỗi chứa sẵn ký hiệu che.
bai[["041"]] <- function() {
  x <- "TS. An đo 3.5 m. Mai đo lại!"
  stopifnot(!grepl("¤",x,fixed=TRUE))
  y <- gsub("TS.","TS¤",x,fixed=TRUE)
  z <- strsplit(y,"(?<=[.!?])\\s+",perl=TRUE)[[1]]
  r <- gsub("¤",".",z,fixed=TRUE)
  stopifnot(length(r)==2, r[1]=="TS. An đo 3.5 m.", paste(r,collapse=" ")==x)
  r
}

# @ 042|Tách từ bằng khớp dài nhất|2|Tokenizer
# ? Viết segmenter từ trái sang phải cho “sinh viên học máy tại Bến Tre” với từ điển đa tiếng.
# > Tại vị trí hiện tại, sinh các cụm dài tối đa ba tiếng theo thứ tự giảm dần. Chọn cụm đầu tiên nằm trong từ điển.
# > Nếu không khớp, giữ một tiếng nguyên văn rồi tiến lên. Nối các tiếng cùng từ bằng gạch dưới để dễ đếm.
# = Kết quả gồm bốn từ theo từ điển mẫu. “tại” được giữ nhờ nhánh dự phòng nên không mất tiếng.
# + Bỏ “học máy” khỏi từ điển, chạy lại và ghi số ranh giới phát sinh.
bai[["042"]] <- function() {
  x <- strsplit("sinh viên học máy tại Bến Tre"," ")[[1]]
  tu <- c("sinh viên","học","học máy","Bến Tre")
  i <- 1
  r <- character()
  while (i <= length(x)) {
    for (k in min(3,length(x)-i+1):1) {
      w <- paste(x[i:(i+k-1)],collapse=" ")
      if (w %in% tu || k==1) break
    }
    r <- c(r,gsub(" ","_",w,fixed=TRUE))
    i <- i+k
  }
  stopifnot(identical(r,c("sinh_viên","học_máy","tại","Bến_Tre")))
  r
}

# @ 043|Liệt kê các cách tách từ mơ hồ|2|Vcorplus
# ? Cụm “học sinh học” có thể được phân đoạn theo những cách nào trong từ điển nhỏ?
# > Thử mọi tiền tố hợp lệ của phần chưa đọc. Mỗi kết thúc tiền tố là một điểm bắt đầu mới.
# > Đệ quy trên phần còn lại, chỉ nhận đường đi phủ hết câu. Tại cuối câu trả một hậu tố rỗng để nối kết quả.
# = Có hai đường đi hợp lệ, “học | sinh học” và “học sinh | học”. Chỉ dựa vào từ điển chưa chọn được ý định người viết.
# + Thêm mục “sinh” và đếm lại số đường đi. Với câu dài, hãy lưu kết quả cho từng vị trí để tránh tính lại.
bai[["043"]] <- function() {
  x <- c("học","sinh","học")
  tu <- c("học","học sinh","sinh học")
  tach <- function(i) {
    if (i > length(x)) return("")
    ds <- character()
    for (j in i:length(x)) {
      w <- paste(x[i:j],collapse=" ")
      if (w %in% tu) for (duoi in tach(j+1))
        ds <- c(ds, if (duoi=="") w else paste(w,duoi,sep=" | "))
    }
    ds
  }
  r <- tach(1)
  stopifnot(length(r)==2, "học | sinh học" %in% r, "học sinh | học" %in% r)
  r
}

# @ 044|Tách từ tối ưu bằng quy hoạch động|3|kifa
# ? Trên câu bài 43, tìm cách tách có tích xác suất từ lớn nhất. Khi nào khớp dài nhất sai?
# > Gán xác suất minh họa học = 0,4, học sinh = 0,2, sinh học = 0,4. Lưu điểm log tốt nhất ở từng ranh giới, điểm trước câu bằng 0.
# > Với mỗi từ kết thúc ở j, thử cộng log xác suất vào điểm của tiền tố trước nó. Lưu vị trí thắng rồi truy vết từ cuối câu.
# = Đường “học | sinh học” đạt 0,16, gấp đôi cách khớp dài nhất từ trái. Đây là giả thiết các từ độc lập trên một từ vựng nhỏ.
# + Đổi xác suất của “học sinh” thành 0,5 và “sinh học” thành 0,1. Xác định đường thắng mới.
bai[["044"]] <- function() {
  x <- c("học","sinh","học")
  p <- c("học"=.4,"học sinh"=.2,"sinh học"=.4)
  n <- length(x)
  d <- c(0,rep(-Inf,n))
  truoc <- integer(n)
  for (j in 1:n) for (i in 1:j) {
    w <- paste(x[i:j],collapse=" ")
    if (!w %in% names(p)) next
    z <- d[i]+log(p[[w]])
    if (z>d[j+1]) {
      d[j+1] <- z
      truoc[j] <- i
    }
  }
  stopifnot(is.finite(d[n+1]))
  j <- n
  tu <- character()
  while (j>0) {
    i <- truoc[j]
    tu <- c(paste(x[i:j],collapse=" "),tu)
    j <- i-1
  }
  r <- list(tu=tu, diem=exp(d[n+1]))
  stopifnot(all(tu==c("học","sinh học")), abs(r$diem-.16)<1e-9)
  r
}

# @ 045|Chấm ranh giới phân đoạn bằng F1|2|Vcorplus
# ? So sánh “sinh_viên học_máy tốt” với “sinh viên học_máy tốt”. Hệ thống đặt thừa ranh giới nào?
# > Chuyển mỗi từ thành số tiếng. Lấy tổng tích lũy và bỏ mốc cuối câu vì mọi hệ thống đều kết thúc ở đó.
# > Giao hai tập ranh giới cho số lần đúng. Dùng hai kích thước tập làm mẫu số precision và recall.
# = Ranh giới thừa sau tiếng 1 làm precision bằng 2/3, recall vẫn bằng 1. F1 ranh giới bằng 0,8, khác cách chấm khớp toàn từ.
# + Tách thêm “học_máy” và tính lại. Trước khi chấm hãy xác nhận hai dãy tiếng nền giống nhau.
bai[["045"]] <- function() {
  a <- c("sinh_viên","học_máy","tốt")
  b <- c("sinh","viên","học_máy","tốt")
  tieng <- function(x) unlist(strsplit(x,"_"))
  stopifnot(identical(tieng(a),tieng(b)))
  bien <- function(x) head(cumsum(lengths(strsplit(x,"_"))),-1)
  g <- bien(a)
  h <- bien(b)
  tp <- length(intersect(g,h))
  r <- c(P=tp/length(h), R=tp/length(g), F1=2*tp/(length(h)+length(g)))
  stopifnot(identical(as.integer(setdiff(h,g)),1L), abs(r["F1"]-.8)<1e-9)
  r
}

# @ 046|Gán nhãn B, M, E, S cho từng tiếng|2|Tokenizer
# ? Mã hóa các từ “Đại_học”, “Quốc_gia”, “TP” và “Hồ_Chí_Minh” thành nhãn ranh giới trên từng tiếng.
# > Từ một tiếng nhận S. Từ dài hơn nhận B ở đầu, E ở cuối và M cho mọi tiếng nằm giữa.
# > Trải phẳng hai danh sách song song, kiểm tra số nhãn S và B bằng số từ gốc.
# = “Hồ_Chí_Minh” tạo B M E. Kiểu nhãn này cho phép huấn luyện một bộ phân đoạn như bài toán gán nhãn chuỗi.
# + Viết hàm giải mã ngược, báo lỗi nếu mở đầu bằng M hoặc kết thúc khi vẫn đang ở B.
bai[["046"]] <- function() {
  x <- strsplit(c("Đại_học","Quốc_gia","TP","Hồ_Chí_Minh"),"_")
  tag <- function(n) if (n==1) "S" else c("B",rep("M",n-2),"E")
  y <- unlist(lapply(lengths(x),tag))
  r <- data.frame(tieng=unlist(x), nhan=y)
  stopifnot(sum(y %in% c("B","S"))==length(x), paste(y,collapse="")=="BEBESBME")
  r
}

# @ 047|Khôi phục dấu bằng ngữ cảnh bên trái|2|vinkey
# ? Cùng khóa “ban”, chọn “bàn” hay “bạn” trong “cái ban” và “người ban”?
# > Lập bảng đếm hai tiếng theo sau mỗi ngữ cảnh. Thêm một vào mọi ô để giữ xác suất dương.
# > Chia cho tổng hàng rồi chọn cột có xác suất cao nhất. Gắn lại ngữ cảnh và báo độ tin cậy theo mô hình.
# = “cái bàn” và “người bạn” cùng thắng với xác suất 0,8. Hai ứng viên chưa bao phủ các nghĩa khác như “ban” trong “ủy ban”.
# + Thêm ngữ cảnh “ủy” và cột “ban”. Nếu hai điểm gần bằng nhau, đề xuất khi nào nên hỏi người gõ.
bai[["047"]] <- function() {
  n <- matrix(c(7,1,1,7),2,byrow=TRUE,
              dimnames=list(c("cái","người"),c("bàn","bạn")))
  p <- (n+1)/rowSums(n+1)
  j <- max.col(p,ties.method="first")
  r <- data.frame(cum=paste(rownames(p),colnames(p)[j]),
                  p=p[cbind(1:2,j)])
  stopifnot(all(r$cum==c("cái bàn","người bạn")), all(r$p==.8))
  r
}

# @ 048|Sửa lỗi chính tả bằng khoảng cách và tần suất|2|VNIKey
# ? Xếp hạng cách sửa “trườnng” trong một từ điển có ba từ gần giống.
# > Dùng adist đếm số phép chèn, xóa, thay ký tự. Giữ ứng viên cách tối đa hai phép để tránh sửa quá xa.
# > Xếp số lỗi tăng dần, rồi ưu tiên tần suất lớn nếu bằng lỗi. Khi cả hai bằng nhau, giữ thứ tự từ điển.
# = “trường” chỉ cần xóa một n. Từ phổ biến hơn vẫn có thể sai ngữ cảnh, vì vậy nên hiển thị danh sách để người dùng chọn.
# + Thử “trườn” như một từ hợp lệ. Thêm nó vào từ điển rồi kiểm tra quy tắc giữ nguyên.
bai[["048"]] <- function() {
  v <- c("trường","trưởng","trương")
  n <- c(50,30,70)
  d <- as.numeric(adist("trườnng",v,useBytes=FALSE))
  i <- order(d,-n,seq_along(v))
  i <- i[d[i]<=2]
  r <- data.frame(tu=v[i], sua=d[i], dem=n[i])
  stopifnot(r$tu[1]=="trường", r$sua[1]==1)
  r
}

# @ 049|Một vòng học từ con bằng BPE|3|Tokenizer
# ? Tìm cặp ký tự được gộp đầu tiên khi học Byte Pair Encoding trên “học”, “họp” và “đọc”.
# > Tạo cặp kề nhau trong từng từ để tránh vượt ranh giới. Nhân mỗi cặp với số lần xuất hiện của từ chứa nó.
# > Cộng số đếm theo cặp, lấy cặp có trọng số lớn nhất và thay bằng một đơn vị mới ở từng từ.
# = “h ọ” nhận 5 lượt và “ọ c” nhận 4. Đây là BPE trên ký tự Unicode, khác cách bắt đầu từ 256 byte.
# + Tăng số lần “đọc” lên 4 rồi xác định cặp thắng. Theo dõi số đơn vị giảm sau một vòng.
bai[["049"]] <- function() {
  tu <- c("học","họp","đọc")
  tan_so <- c(3,2,1)
  x <- strsplit(tu,"")
  cap <- lapply(x,function(z) paste(head(z,-1),tail(z,-1)))
  n <- tapply(rep(tan_so,lengths(cap)),unlist(cap),sum)
  chon <- names(n)[which.max(n)]
  z <- vapply(x,paste,"",collapse=" ")
  r <- list(cap=chon, dem=unname(max(n)),
            moi=gsub(chon,gsub(" ","",chon),z,fixed=TRUE))
  stopifnot(chon=="h ọ", max(n)==5, r$moi[1]=="họ c")
  r
}

# @ 050|Đối chiếu bộ tách từ trên cùng câu|2|NLP2026
# ? So hai segmenter bằng tỉ lệ khớp toàn câu trên ba ví dụ đã gán nhãn. Tìm câu mà cả hai vẫn sai.
# > Dùng gạch dưới để đánh dấu từ nhiều tiếng. Kiểm tra sau khi bỏ ranh giới thì tiếng gốc của cả ba bản vẫn trùng.
# > So chuỗi theo đúng từng ID. Báo điểm khớp toàn câu của từng hệ và liệt kê lỗi chung để bổ sung bài kiểm tra.
# = B đạt 2/3 còn A đạt 1/3. Câu thứ ba là điểm yếu chung và cần xem lại từ điển “thành phố”.
# + Dùng cách chấm theo ranh giới ở bài 45. Phân tích vì sao điểm toàn câu nhạy với câu dài.
bai[["050"]] <- function() {
  g <- c("học_sinh đọc","Bến_Tre đẹp","thành_phố mới")
  a <- c("học sinh đọc","Bến_Tre đẹp","thành phố mới")
  b <- c("học_sinh đọc","Bến_Tre đẹp","thành phố mới")
  nen <- function(z) gsub("_"," ",z,fixed=TRUE)
  stopifnot(identical(nen(a),nen(g)),identical(nen(b),nen(g)))
  r <- list(A=mean(a==g),B=mean(b==g),cung_sai=which(a!=g & b!=g))
  stopifnot(r$A==1/3, r$B==2/3, r$cung_sai==3)
  r
}

# @ 051|POS tagging bằng từ điển và nhãn dự phòng|1|Vcorplus
# ? Gán từ loại cho “Lan đọc sách mới” khi từ điển thiếu mục “mới”.
# > Tra từng từ trong bảng nhãn theo quy ước UPOS. Ghi lại vị trí tra thất bại trước khi điền giá trị thay thế.
# > Dùng X cho mục chưa biết trong bộ gán nhãn mẫu. Trả cả từ và nhãn để người duyệt thấy chỗ cần sửa.
# = Ba từ nhận PROPN, VERB, NOUN. Nhãn X đánh dấu thiếu thông tin ở vị trí cuối. Người duyệt có thể chọn ADJ theo ngữ cảnh.
# + Thêm “mới” vào câu “Lan mới đọc sách”. Vì sao gán cố định ADJ có thể gây lỗi?
bai[["051"]] <- function() {
  x <- c("Lan","đọc","sách","mới")
  tu <- c("Lan"="PROPN","đọc"="VERB","sách"="NOUN")
  y <- unname(tu[x])
  thieu <- is.na(y)
  y[thieu] <- "X"
  r <- data.frame(tu=x, UPOS=y, can_duyet=thieu)
  stopifnot(all(y==c("PROPN","VERB","NOUN","X")), sum(thieu)==1)
  r
}

# @ 052|Phân biệt danh từ và động từ theo ngữ cảnh|2|vinkey
# ? Từ “bàn” có cùng từ loại trong “cái bàn gỗ” và “đang bàn việc” không?
# > Xác định vị trí từ đích trong từng câu đã tách. Trích từ ngay bên trái làm đặc trưng ngữ cảnh.
# > Áp dụng luật nhỏ, sau “cái” chọn NOUN và sau “đang” chọn VERB. Nếu thiếu tín hiệu thì để X cho người duyệt.
# = Hai lần “bàn” nhận hai nhãn. Câu “họ bàn kế hoạch” cho thấy giới hạn của luật chỉ nhìn một từ bên trái.
# + Thêm một quy tắc dùng từ theo sau và thử câu “bàn này mới”.
bai[["052"]] <- function() {
  x <- c("cái bàn gỗ","đang bàn việc","họ bàn kế_hoạch")
  gan <- function(s) {
    z <- strsplit(s," ")[[1]]
    i <- match("bàn",z)
    if (is.na(i) || i==1) return("X")
    switch(z[i-1], "cái"="NOUN","đang"="VERB","X")
  }
  r <- data.frame(cau=x, POS=vapply(x,gan,"",USE.NAMES=FALSE))
  stopifnot(identical(r$POS,c("NOUN","VERB","X")))
  r
}

# @ 053|Giải mã POS bằng mô hình Markov ẩn|3|kifa
# ? Với “em học”, hãy tìm chuỗi nhãn tốt nhất trong hai trạng thái N và V của mô hình HMM nhỏ.
# > Xác định phân bố ban đầu, xác suất chuyển giữa nhãn và xác suất phát từ khi đã biết nhãn. Dùng N để gom nhóm danh ngữ cho ví dụ.
# > Nhân bốn thừa số cho mỗi trong bốn đường đi rồi chọn cực đại. Có thể kiểm chứng kết quả Viterbi bằng vét cạn khi câu ngắn.
# = Đường N → V đạt 0,8 × 0,7 × 0,8 × 0,9 = 0,4032. Đây là xác suất đồng thời, muốn có hậu nghiệm cần chia cho tổng mọi đường.
# + Chuyển sang tính log như bài 17 và thêm một từ để thấy số đường đi tăng gấp đôi.
bai[["053"]] <- function() {
  nhan <- c("N","V")
  start <- c(.8,.2)
  A <- rbind(c(.2,.8),c(.6,.4))
  B <- rbind(c(.7,.3),c(.1,.9))
  colnames(B) <- c("em","học")
  diem <- outer(start*B[,"em"],B[,"học"]) * A
  dimnames(diem) <- list(nhan,nhan)
  ij <- which(diem==max(diem),arr.ind=TRUE)[1,]
  r <- list(POS=nhan[ij], dong_thoi=max(diem), hau_nghiem=max(diem)/sum(diem))
  stopifnot(all(r$POS==c("N","V")), abs(r$dong_thoi-.4032)<1e-10)
  r
}

# @ 054|Đọc ma trận nhầm lẫn từ loại|2|NLP2026
# ? Một hệ thống POS thường lẫn danh từ và động từ. Nhãn nào có recall thấp nhất?
# > Đặt nhãn tham chiếu trên hàng, dự đoán trên cột. Cố định cùng thứ tự nhãn để đường chéo là số đúng.
# > Chia đường chéo cho tổng hàng để tìm recall từng lớp. Lấy tổng đường chéo chia tổng mẫu để có accuracy.
# = VERB chỉ trúng một trong hai vị trí, trong khi ADJ trúng cả hai. Cần xem thêm số mẫu từng lớp khi diễn giải.
# + Dùng tổng cột thay tổng hàng để tính precision, sau đó so macro-F1 và accuracy.
bai[["054"]] <- function() {
  v <- c("NOUN","VERB","ADJ")
  g <- v[c(1,1,1,2,2,3,3)]
  p <- v[c(1,2,1,1,2,3,3)]
  m <- table(factor(g,levels=v),factor(p,levels=v))
  rec <- diag(m)/rowSums(m)
  r <- list(ma_tran=m, recall=rec, accuracy=sum(diag(m))/sum(m))
  stopifnot(names(which.min(rec))=="VERB", r$accuracy==5/7)
  r
}

# @ 055|Đọc quan hệ phụ thuộc từ CoNLL-U|2|Vcorplus
# ? Từ ba dòng CoNLL-U tự tạo, tìm vị từ trung tâm và hai từ phụ thuộc trong “Lan đọc sách”.
# > Đọc đúng mười trường ngăn bằng tab. Cột 1 là ID, cột 2 là dạng chữ, cột 7 là HEAD và cột 8 là quan hệ.
# > Tìm hàng HEAD bằng 0. Ghép ID các từ có HEAD bằng ID gốc với quan hệ tương ứng và kiểm tra tham chiếu.
# = “đọc” là gốc, “Lan” là chủ ngữ nsubj và “sách” là tân ngữ obj. Ví dụ chỉ gồm ID nguyên, chưa xử lý dòng từ đa thành phần.
# + Thêm một trạng từ rồi kiểm tra HEAD. Thử sửa một HEAD thành 99 để tìm tham chiếu hỏng.
bai[["055"]] <- function() {
  s <- c("1\tLan\t_\tPROPN\t_\t_\t2\tnsubj\t_\t_",
         "2\tđọc\t_\tVERB\t_\t_\t0\troot\t_\t_",
         "3\tsách\t_\tNOUN\t_\t_\t2\tobj\t_\t_")
  m <- do.call(rbind,strsplit(s,"\t"))
  id <- as.integer(m[,1])
  h <- as.integer(m[,7])
  stopifnot(ncol(m)==10, sum(h==0)==1, all(h %in% c(0,id)))
  g <- id[h==0]
  i <- which(h==g)
  r <- list(goc=m[h==0,2], phu_thuoc=setNames(m[i,2],m[i,8]))
  stopifnot(r$goc=="đọc", r$phu_thuoc["obj"]=="sách")
  r
}

# @ 056|Nhận dạng thực thể bằng danh mục địa danh|2|Vcorplus
# ? Gán nhãn BIO cho “Mai đến Bến Tre” với tên người, tỉnh và một tên ngắn cùng tiền tố.
# > Thử cụm hai tiếng trước rồi mới xét một tiếng. Nếu khớp, chọn loại PER hoặc LOC từ danh mục.
# > Gán B cho tiếng đầu, I cho phần tiếp nối, O cho tiếng ngoài thực thể. Bỏ qua toàn bộ cụm đã xử lý để tránh ghi đè.
# = Ưu tiên “Bến Tre” nên cả địa danh nhận B-LOC và I-LOC. “Mai” có thể là thời gian trong câu khác, danh mục cần thêm ngữ cảnh.
# + Đổi câu thành “Mai là ngày nghỉ” rồi chỉ ra báo động giả. Bổ sung một luật giảm lỗi này.
bai[["056"]] <- function() {
  x <- c("Mai","đến","Bến","Tre")
  ds <- c("Mai"="PER","Bến"="LOC","Bến Tre"="LOC")
  y <- rep("O",length(x))
  i <- 1
  while (i<=length(x)) {
    for (k in min(2,length(x)-i+1):1) {
      w <- paste(x[i:(i+k-1)],collapse=" ")
      if (w %in% names(ds)) {
        y[i:(i+k-1)] <- paste0(c("B-",rep("I-",k-1)),ds[[w]])
        break
      }
    }
    i <- i+k
  }
  r <- data.frame(tieng=x,BIO=y)
  stopifnot(all(y==c("B-PER","O","B-LOC","I-LOC")))
  r
}

# @ 057|Bắt lỗi chuỗi nhãn BIO trong NER|2|Vcorplus
# ? Phát hiện nhãn I đứng đầu câu, sau O hoặc tiếp nối một loại thực thể khác.
# > Thêm O giả ở trước câu. Với mỗi nhãn I-X, xét nhãn ngay trước có thuộc B-X hoặc I-X hay không.
# > Đánh dấu vị trí sai và tạo bản đề nghị sửa thành B-X. Giữ bản gốc để người gán nhãn quyết định.
# = Vị trí 1, 3 và 5 vi phạm. Tự sửa tạo được chuỗi hợp lệ về hình thức nhưng ranh giới thật vẫn cần kiểm tra.
# + Chạy lại hàm kiểm tra trên bản đề nghị. Thêm kiểm tra từ vựng loại nhãn được phép.
bai[["057"]] <- function() {
  x <- c("I-PER","O","I-LOC","B-ORG","I-LOC","I-LOC")
  loi <- function(y) {
    truoc <- c("O",head(y,-1))
    which(startsWith(y,"I-") & truoc != y & truoc != sub("^I-","B-",y))
  }
  i <- loi(x)
  z <- x
  z[i] <- sub("^I-","B-",x[i])
  r <- list(sai=i, de_nghi=z)
  stopifnot(all(i==c(1,3,5)), !length(loi(z)))
  r
}

# @ 058|F1 thực thể khớp chính xác|2|NLP2026
# ? Một hệ NER chỉ lấy “Bến” trong “Bến Tre”. Nó được tính đúng bao nhiêu thực thể?
# > Biểu diễn thực thể bằng bộ ba vị trí đầu, vị trí cuối tính cả hai biên và loại. Khóa phải trùng cả ba thành phần trên cùng câu.
# > Đếm khóa trùng là TP. Khóa thừa là FP, khóa thiếu là FN. Tính F1 bằng 2TP chia tổng số thực thể ở hai bản.
# = Chỉ tên người trùng hoàn toàn. Địa danh bị cắt tạo một FP và một FN nên F1 còn 0,5.
# + Sửa biên đúng nhưng đổi LOC thành ORG. So điểm khớp tuyệt đối với điểm theo từng tiếng ở bài 23.
bai[["058"]] <- function() {
  x <- c("Mai","đến","Bến","Tre")
  khoa <- function(a,b,k) paste(a,b,k,sep="-")
  g <- khoa(c(1,3),c(1,4),c("PER","LOC"))
  p <- khoa(c(1,3),c(1,3),c("PER","LOC"))
  tp <- length(intersect(g,p))
  r <- list(TP=tp, thua=setdiff(p,g), thieu=setdiff(g,p),
            F1=2*tp/(length(p)+length(g)))
  stopifnot(r$F1==.5, r$thieu=="3-4-LOC", x[4]=="Tre")
  r
}

# @ 059|Trích quan hệ người và nơi làm việc|2|llmpdf
# ? Trích bộ ba từ “Lan làm việc tại Đại học A” sau khi đã biết biên thực thể.
# > Dùng nhãn để tìm tên người và tổ chức trong câu đơn chỉ có một thực thể mỗi loại. Kiểm tra người đứng trước tổ chức.
# > Đọc toàn bộ cụm giữa hai thực thể và so với mẫu “làm việc tại”. Chỉ phát sinh quan hệ nếu khớp trọn cụm.
# = Câu khẳng định cho bộ ba có chủ thể Lan. Bản có “không” bị loại, tránh suy diễn sai do bỏ qua phủ định.
# + Thử câu “Lan từng làm việc tại Đại học A”. Mở rộng bộ ba bằng thông tin thời gian thay vì bỏ từ “từng”.
bai[["059"]] <- function() {
  trich <- function(x,y) {
    a <- which(y=="PER")
    b <- which(y=="ORG")
    if (!length(a) || !length(b) || min(b)<=max(a)+1) return(NULL)
    cum <- paste(x[(max(a)+1):(min(b)-1)],collapse=" ")
    if (cum!="làm việc tại") return(NULL)
    c(ai=paste(x[a],collapse=" "),quan_he=cum,noi=paste(x[b],collapse=" "))
  }
  x <- c("Lan","làm","việc","tại","Đại","học","A")
  y <- c("PER","O","O","O","ORG","ORG","ORG")
  r <- trich(x,y)
  phu_dinh <- trich(append(x,"không",1),append(y,"O",1))
  stopifnot(r["noi"]=="Đại học A", is.null(phu_dinh))
  r
}

# @ 060|Độ nhất trí giữa hai người gán nhãn|2|Vcorplus
# ? Hai sinh viên cùng gán PER hoặc O cho tám tiếng. Độ nhất trí còn bao nhiêu khi trừ mức trùng ngẫu nhiên?
# > Tính tỉ lệ đồng ý quan sát được. Ước lượng mức ngẫu nhiên bằng tổng tích tỉ lệ biên của hai người theo từng nhãn.
# > Tính Cohen κ = (pₒ − pₑ)/(1 − pₑ). Nếu pₑ bằng 1, để trống vì mẫu số bằng 0.
# = Hai người đồng ý 6/8 vị trí. Sau điều chỉnh, κ bằng 0,5. Hãy xem lại hai vị trí bất đồng trước khi hợp nhất nhãn.
# + Tạo ví dụ cả hai chỉ gán O. Vì sao accuracy cao vẫn chưa chứng minh quy tắc gán PER rõ ràng?
bai[["060"]] <- function() {
  a <- c("PER","PER","O","O","PER","O","O","PER")
  b <- c("PER","O","O","O","PER","PER","O","PER")
  v <- union(a,b)
  po <- mean(a==b)
  pe <- sum(prop.table(table(factor(a,v)))*prop.table(table(factor(b,v))))
  r <- list(dong_y=po, kappa=if (pe<1) (po-pe)/(1-pe) else NA_real_,
            can_xem=which(a!=b))
  stopifnot(r$kappa==.5, all(r$can_xem==c(2,6)))
  r
}

# @ 061|TF-IDF cho tìm kiếm học liệu|2|llmpdf
# ? Trong ba tài liệu “học máy”, “học sâu”, “học máy nhanh”, từ nào giúp phân biệt tài liệu thứ nhất?
# > Lập ma trận số lượt từ trên từng tài liệu. Đếm số tài liệu chứa mỗi từ để có document frequency.
# > Dùng IDF = ln(N/df) và nhân theo cột với TF thô. Giữ số 0 cho từ vắng mặt.
# = “học” có mặt cả ba tài liệu nên IDF bằng 0. “máy” có trọng số ln(3/2) trong tài liệu đầu.
# + Thêm tài liệu “xử lý ảnh” rồi tính lại IDF của “học”. So sánh với biến thể làm trơn cộng một.
bai[["061"]] <- function() {
  docs <- strsplit(c("học máy","học sâu","học máy nhanh")," ")
  v <- unique(unlist(docs))
  tf <- t(vapply(docs,function(x)
    tabulate(match(x,v),length(v)),integer(length(v))))
  colnames(tf) <- v
  df <- colSums(tf>0)
  r <- sweep(tf,2,log(nrow(tf)/df),"*")
  stopifnot(all(r[,"học"]==0), abs(r[1,"máy"]-log(1.5))<1e-10)
  r
}

# @ 062|Ma trận đồng xuất hiện theo cửa sổ|2|Student
# ? Đếm những từ đứng sát “học” trong hai câu, giữ riêng ranh giới từng câu.
# > Lập ma trận vuông có cùng từ vựng ở hai trục. Với mỗi cặp kề, cộng một ở cả chiều trái và chiều phải.
# > Kiểm tra tính đối xứng và tổng số đếm bằng hai lần số cặp. Đọc hàng “học” như một vectơ ngữ cảnh.
# = “máy” xuất hiện hai lần cạnh “học”. Cặp “máy em” bị loại vì nằm khác câu.
# + Mở rộng bán kính đến hai từ và dùng trọng số nghịch đảo khoảng cách.
bai[["062"]] <- function() {
  ds <- strsplit(c("tôi học máy","em học máy")," ")
  v <- unique(unlist(ds))
  m <- matrix(0,length(v),length(v),dimnames=list(v,v))
  for (x in ds) for (j in 2:length(x)) {
    a <- x[j-1]
    b <- x[j]
    m[a,b] <- m[a,b]+1
    m[b,a] <- m[b,a]+1
  }
  r <- m
  stopifnot(isSymmetric(m), sum(m)==8, m["học","máy"]==2, m["máy","em"]==0)
  r
}

# @ 063|PPMI và liên kết giữa các từ|2|NLP2026
# ? Từ “đọc” đi với “sách” mạnh hơn mức ngẫu nhiên bao nhiêu trên bảng đếm minh họa?
# > Chia toàn bảng cho tổng để được xác suất đồng thời. Nhân hai phân bố biên để xây phân bố giả định độc lập.
# > Ở từng ô dương, tính log₂ tỉ số quan sát trên kỳ vọng. Giữ giá trị lớn hơn 0, các ô bằng 0 hoặc liên kết âm nhận 0.
# = “đọc sách” nhận log₂(1,6) xấp xỉ 0,678 bit. PPMI dễ làm cặp hiếm nổi bật nên cần đặt ngưỡng đếm khi dùng kho lớn.
# + Tăng số “đọc báo” lên 4 rồi kiểm tra giá trị PPMI của “đọc sách”.
bai[["063"]] <- function() {
  m <- rbind("đọc"=c("sách"=4,"báo"=1),"in"=c("sách"=1,"báo"=4))
  p <- m/sum(m)
  e <- outer(rowSums(p),colSums(p))
  r <- matrix(0,2,2,dimnames=dimnames(m))
  ok <- p>0 & e>0
  r[ok] <- pmax(0, log2(p[ok]/e[ok]))
  stopifnot(abs(r[1,1]-log2(1.6))<1e-9, r[1,2]==0)
  r
}

# @ 064|Word embeddings từ phân rã SVD|3|Student
# ? Nén bốn vectơ từ có ba chiều ngữ cảnh xuống hai chiều rồi kiểm tra quan hệ giữa “đọc” và “xem”.
# > Phân rã ma trận X = U D Vᵀ. Lấy hai cột đầu của U và nhân với hai giá trị kỳ dị tương ứng.
# > Tái dựng ma trận xấp xỉ bằng cách nhân với Vᵀ rút gọn. Tính cosine giữa hai hàng đã nén và tổng bình phương phần dư.
# = Sai số bình phương bằng bình phương giá trị kỳ dị bị bỏ. Dấu từng trục có thể đảo giữa các thư viện nên hãy so cosine và sai số.
# + Giữ một chiều, tính lại sai số và chỉ ra thông tin ngữ cảnh nào bị mất.
bai[["064"]] <- function() {
  x <- rbind("đọc"=c(5,4,0),"xem"=c(4,5,0),
             "ăn"=c(0,0,6),"uống"=c(0,0,4))
  s <- svd(x)
  z <- s$u[,1:2] %*% diag(s$d[1:2])
  x2 <- z %*% t(s$v[,1:2])
  cos12 <- sum(z[1,]*z[2,])/sqrt(sum(z[1,]^2)*sum(z[2,]^2))
  r <- c(cosine=cos12, SSE=sum((x-x2)^2))
  stopifnot(abs(r[2]-s$d[3]^2)<1e-8, abs(cos12-1)<1e-8)
  r
}

# @ 065|Word2Vec · cặp học Skip-gram|2|Student
# ? Tạo các cặp từ trung tâm và từ ngữ cảnh từ “sinh_viên học tiếng_Việt” với bán kính một.
# > Duyệt từng từ trung tâm. Lấy các vị trí trong khoảng i − 1 đến i + 1, cắt ở biên và loại chính i.
# > Mỗi vị trí còn lại sinh một cặp có hướng. Một cặp đảo chiều biểu diễn một lần dự đoán khác.
# = Từ “học” ở giữa có hai ngữ cảnh. Hai đầu mỗi bên có một, tổng cộng bốn cặp dương cho Skip-gram.
# + Đổi bán kính thành 2. So các cặp mới với ma trận đồng xuất hiện bài 62.
bai[["065"]] <- function() {
  x <- c("sinh_viên","học","tiếng_Việt")
  w <- 1
  ds <- lapply(seq_along(x),function(i) {
    j <- which(abs(seq_along(x)-i)<=w & seq_along(x)!=i)
    data.frame(tam=rep(x[i],length(j)), canh=x[j])
  })
  r <- do.call(rbind,ds)
  stopifnot(nrow(r)==4, sum(r$tam=="học")==2, r$canh[1]=="học")
  r
}

# @ 066|Word2Vec · một bước negative sampling|3|TritCore
# ? Cập nhật vectơ trung tâm “học” với ngữ cảnh dương “máy” và mẫu âm “mưa”. Kiểm tra mất mát có giảm.
# > Nhân ma trận ngữ cảnh với vectơ trung tâm rồi dùng sigmoid. Với nhãn 1 và 0, đạo hàm theo từng logit là xác suất trừ nhãn.
# > Cố định hai vectơ ngữ cảnh trong bài này. Nhân chuyển vị để có gradient theo tâm, trừ 0,2 lần gradient và tính lại tổng binary cross-entropy.
# = Bước cập nhật đưa “học” gần “máy” hơn theo tích vô hướng. Một bước minh họa chưa tạo được bộ embedding dùng chung.
# + Cập nhật thêm ma trận ngữ cảnh bằng gradient tính từ vectơ tâm cũ. So mức giảm sau cùng.
bai[["066"]] <- function() {
  v <- c(.2,-.1)
  U <- rbind("máy"=c(.4,.3),"mưa"=c(-.3,.2))
  y <- c(1,0)
  xac_suat <- function(x) plogis(drop(U %*% x))
  loss <- function(x) {
    p <- xac_suat(x)
    -sum(y*log(p)+(1-y)*log1p(-p))
  }
  grad <- drop(crossprod(U,xac_suat(v)-y))
  moi <- v-.2*grad
  r <- list(truoc=loss(v), sau=loss(moi), tam_moi=moi)
  stopifnot(r$sau<r$truoc, xac_suat(moi)[1]>xac_suat(v)[1])
  r
}

# @ 067|Word2Vec · CBOW dự đoán từ ở giữa|2|Student
# ? Trong “em … sách”, hãy dự đoán từ còn thiếu bằng Continuous Bag of Words (CBOW).
# > Trung bình vectơ “em” và “sách” để tạo biểu diễn ngữ cảnh. Dùng ma trận đầu ra minh họa có ba hàng ứng viên.
# > Nhân từng hàng với vectơ trung bình rồi áp dụng softmax ổn định. Chọn nhãn có xác suất lớn nhất.
# = “đọc” thắng trên bộ trọng số đặt tay. CBOW trung bình giữ nguyên kết quả khi tráo hai phía nên không nhận ra trật tự.
# + Thay vectơ “sách” bằng một vectơ thiên về “ăn”. Tìm điểm mà hai xác suất đứng đầu bằng nhau.
bai[["067"]] <- function() {
  E <- rbind("em"=c(.8,.2),"sách"=c(.6,.4))
  U <- rbind("đọc"=c(2,1),"ăn"=c(-1,2),"ngủ"=c(0,-1))
  h <- colMeans(E)
  z <- drop(U %*% h)
  p <- exp(z-max(z))
  p <- p/sum(p)
  r <- list(tu=names(which.max(p)), xac_suat=p)
  stopifnot(r$tu=="đọc", abs(sum(p)-1)<1e-9)
  r
}

# @ 068|Huấn luyện Skip-gram trên kho nhỏ|3|Student
# ? Cho bốn cặp dương giữa “học”, “đọc”, “máy”, “sách” và bốn cặp âm cố định. Học đồng thời hai bảng vectơ.
# > Một hàng là từ trung tâm, một cột là ngữ cảnh. Nhãn 1 là cặp quan sát, 0 là cặp âm được chọn cho bài.
# > Tính sai số sigmoid cho cả ma trận. Tính hai gradient từ cùng trạng thái cũ rồi cập nhật 60 vòng để so tổn thất.
# = Mất mát giảm trên các cặp đã học. Ở thí nghiệm lớn cần chọn mẫu âm từ phân bố xác định và chấm trên cặp chưa thấy.
# + Giảm số vòng xuống 5, giữ nguyên khởi tạo và báo mức thay đổi mất mát. Sau đó thử một cặp âm khác.
bai[["068"]] <- function() {
  V <- rbind("học"=c(.1,.2),"đọc"=c(-.2,.1))
  U <- rbind("máy"=c(.2,.1),"toán"=c(.1,.2),
             "sách"=c(-.1,.1),"báo"=c(-.2,.2))
  Y <- rbind(c(1,1,0,0),c(0,0,1,1))
  loss <- function(p) -sum(Y*log(p)+(1-Y)*log1p(-p))
  dau <- loss(plogis(V %*% t(U)))
  for (i in 1:60) {
    e <- plogis(V %*% t(U))-Y
    dV <- e %*% U
    dU <- t(e) %*% V
    V <- V-.1*dV
    U <- U-.1*dU
  }
  p <- plogis(V %*% t(U))
  r <- list(truoc=dau,sau=loss(p),diem=round(p,3))
  stopifnot(r$sau<dau, all((p>.5)==Y))
  r
}

# @ 069|Tìm láng giềng trong không gian embedding|2|TriNet
# ? Tìm hai từ gần “sông” nhất trong bảng embedding minh họa có cả vectơ rỗng.
# > Tính chuẩn của từng hàng. Loại những hàng có chuẩn bằng 0 và loại chính truy vấn để tránh kết quả tầm thường.
# > Lấy tích vô hướng với truy vấn, chia tích hai chuẩn rồi xếp giảm dần. Giữ từ kèm theo điểm để đọc kết quả.
# = “kênh” gần “sông” nhất trên hình học đặt tay. Muốn kiểm tra ý nghĩa của embedding đã học cần dữ liệu độc lập.
# + Nhân riêng vectơ “kênh” với 10 rồi so thứ hạng cosine với thứ hạng tích vô hướng.
bai[["069"]] <- function() {
  m <- rbind("sông"=c(1,.1),"kênh"=c(.9,.2),"biển"=c(.7,.6),
             "núi"=c(.1,1),"lạ"=c(0,0))
  n <- sqrt(rowSums(m*m))
  q <- "sông"
  i <- n>0 & rownames(m)!=q
  s <- drop(m[i,,drop=FALSE] %*% m[q,])/(n[i]*n[q])
  r <- head(sort(s,decreasing=TRUE),2)
  stopifnot(identical(names(r),c("kênh","biển")), all(is.finite(r)))
  r
}

# @ 070|Phân loại cảm xúc với Naive Bayes|3|NLP2026
# ? Học từ bốn nhận xét ngắn để phân loại “rất tốt” theo hai lớp tích cực và tiêu cực.
# > Tách từ trong từng lớp rồi đếm trên từ vựng chung. Làm trơn Laplace và chia cho tổng số lượt sau làm trơn của mỗi lớp.
# > Cộng log tiên nghiệm và log xác suất của từng từ truy vấn. Chuẩn hóa điểm bằng softmax để so hai lớp.
# = “Tốt” kéo xác suất về lớp tích cực. Mô hình túi từ dễ sai khi có phủ định hoặc mỉa mai.
# + Thử “không tốt”. Thêm ví dụ chứa phủ định và đặc trưng bigram, rồi chấm trên câu khác tập học.
bai[["070"]] <- function() {
  ds <- list(tich=c("rất tốt","học dễ"), tieu=c("rất khó","học chậm"))
  x <- lapply(ds,function(d) unlist(strsplit(d," ")))
  v <- unique(unlist(x))
  q <- c("rất","tốt")
  z <- vapply(x,function(a) {
    n <- tabulate(match(a,v),length(v))+1
    log(.5) + sum(log(n[match(q,v)]/sum(n)))
  },0)
  w <- exp(z-max(z))
  r <- w/sum(w)
  stopifnot(names(which.max(r))=="tich", abs(r[1]-2/3)<1e-9)
  r
}

# @ 071|Chia tín hiệu thành khung 25 ms|1|BoxSpeech
# ? Một giây tín hiệu 16 kHz tạo bao nhiêu khung dài 25 ms khi bước nhảy là 10 ms?
# > Tạo sóng thử 220 Hz với chỉ số từ 0 đến 15.999. Đổi thời lượng khung và bước nhảy sang số mẫu bằng tần số lấy mẫu.
# > Lấy các vị trí bắt đầu còn đủ chỗ cho một khung. Xếp mỗi khung thành một cột, không đệm phần đuôi.
# = Có 98 khung, mỗi khung 400 mẫu. Phần cuối thiếu 80 mẫu để tạo khung thứ 99 nên quy tắc đệm sẽ làm thay đổi kích thước.
# + Đổi bước nhảy thành 5 ms, tính số khung và phần dữ liệu chồng lên nhau.
bai[["071"]] <- function() {
  fs <- 16000
  song <- .3*sin(2*pi*220*(0:(fs-1))/fs)
  L <- round(.025*fs)
  H <- round(.010*fs)
  dau <- seq(1,length(song)-L+1,by=H)
  frames <- vapply(dau,function(i) song[i:(i+L-1)],numeric(L))
  r <- c(mau=nrow(frames),khung=ncol(frames),du=length(song)-tail(dau,1)-L+1)
  stopifnot(all(r==c(400,98,80)))
  r
}

# @ 072|Phát hiện đoạn có tiếng bằng RMS|2|BoxSpeech
# ? Tìm đoạn hoạt động ở giữa hai khoảng im lặng trong một bản ghi giả lập.
# > Chia tín hiệu 0,5 giây thành năm khung 100 ms. Lấy căn trung bình bình phương để tránh biên độ âm và dương triệt tiêu.
# > Gán cờ cho khung có RMS lớn hơn 0,05. Đổi chỉ số khung về thời điểm bắt đầu tính từ 0 ms.
# = Khung 2 đến 4 vượt ngưỡng, tương ứng đoạn 100 đến trước 400 ms. Đây là VAD theo năng lượng, tiếng ồn lớn cũng có thể kích hoạt.
# + Thêm tiếng nền biên độ 0,08 ở khung đầu. Đề xuất ngưỡng thích nghi từ vài khung im lặng.
bai[["072"]] <- function() {
  fs <- 8000
  a <- rep(c(0,.2,.4,.2,0),each=800)
  song <- a*sin(2*pi*200*(0:3999)/fs)
  m <- matrix(song,nrow=800)
  rms <- sqrt(colMeans(m*m))
  r <- data.frame(bat_dau_ms=(seq_along(rms)-1)*100,
                  RMS=round(rms,4), co_tieng=rms>.05)
  stopifnot(identical(which(r$co_tieng),2:4))
  r
}

# @ 073|Tốc độ đổi dấu của tín hiệu|1|Tokenizer
# ? Hai sóng cùng biên độ nhưng khác tần số có thể được phân biệt bằng tỉ lệ vượt qua mức 0 không?
# > Tạo hai đoạn cùng độ dài, lệch nửa mẫu để tránh đúng điểm 0. Chuyển từng mẫu thành cờ âm hoặc dương.
# > Đếm số lần cờ thay đổi giữa hai mẫu liên tiếp rồi chia cho số cặp. So ZCR của hai đoạn.
# = Đoạn 1.000 Hz đổi dấu gần năm lần nhanh hơn đoạn 200 Hz. ZCR đơn lẻ chưa đủ nhận dạng nguyên âm hay phụ âm.
# + Thêm nhiễu cao tần nhỏ rồi đo lại ZCR. So độ nhạy với RMS ở bài 72.
bai[["073"]] <- function() {
  fs <- 8000
  t <- ((0:1999)+.5)/fs
  x <- .2*sin(2*pi*200*t)
  y <- .2*sin(2*pi*1000*t)
  song <- c(x,y)
  zcr <- function(s) mean(diff(as.integer(s>=0))!=0)
  r <- c(thap=zcr(x),cao=zcr(y))
  stopifnot(r[2]>4.9*r[1], abs(r[2]-.25)<.001)
  r
}

# @ 074|Đỉnh phổ bằng biến đổi Fourier nhanh|2|BoxSpeech
# ? Tìm hai tần số thành phần trong tín hiệu tổng mà không đọc chúng trực tiếp từ tham số khởi tạo.
# > Tính độ lớn FFT. Giữ nửa phổ không âm và đổi vị trí k của R thành (k − 1) × fs/N Hz.
# > Xếp theo biên độ và lấy hai ô mạnh nhất. Mẫu dùng số chu kỳ nguyên trong cửa sổ để hạn chế rò phổ.
# = Các đỉnh ở 250 và 500 Hz có biên độ khác nhau. Với giọng thật, đỉnh cao nhất có thể là một họa âm.
# + Đổi 250 thành 253,5 Hz. So phổ trước và sau khi nhân cửa sổ Hann.
bai[["074"]] <- function() {
  fs <- 8000
  n <- 4000
  t <- (0:(n-1))/fs
  song <- .4*sin(2*pi*250*t)+.15*sin(2*pi*500*t)
  mag <- Mod(fft(song))[1:(n/2+1)]
  k <- order(mag,decreasing=TRUE)[1:2]
  r <- data.frame(Hz=(k-1)*fs/n, bien_do=2*mag[k]/n)
  stopifnot(all(r$Hz==c(250,500)), abs(r$bien_do[1]-.4)<1e-8)
  r
}

# @ 075|Ước lượng F0 bằng tự tương quan|2|Bila-TTS
# ? Ước lượng tần số cơ bản của một âm tuần hoàn có họa âm thứ hai bằng cách dò độ trễ.
# > Thử các độ trễ từ 20 đến 80 mẫu. Với mỗi độ trễ, nhân các cặp mẫu còn chồng nhau và cộng lại.
# > Lấy độ trễ cho tổng lớn nhất rồi tính F0 = fs/độ trễ. Dùng cùng mẫu số chuẩn hóa cho tất cả độ trễ.
# = Độ trễ 40 mẫu ứng với 200 Hz. Tín hiệu thực có thể vô thanh, khi đó cần kiểm tra độ tin cậy trước khi xuất F0.
# + Giảm thành phần 200 Hz và tăng thành phần 400 Hz. Tìm ví dụ bị nhầm quãng tám.
bai[["075"]] <- function() {
  fs <- 8000
  t <- (0:3199)/fs
  song <- .3*sin(2*pi*200*t)+.1*sin(2*pi*400*t)
  lag <- 20:80
  a <- vapply(lag,function(k)
    sum(head(song,-k)*tail(song,-k))/sum(song^2),0)
  k <- lag[which.max(a)]
  r <- c(tre=k,F0=fs/k,tu_quan=max(a))
  stopifnot(k==40, r["F0"]==200, r[3]>.9)
  r
}

# @ 076|Lượng tử hóa âm thanh thành trit|2|TritCore
# ? Dùng ba mức cho biên độ âm thanh và đo sai số khi tái dựng sóng.
# > Sinh một sóng có biên độ thay đổi. Đặt vùng chết quanh 0, lấy dấu ở phần vượt ngưỡng để thu được −1, 0, 1.
# > Ước lượng hệ số tái dựng trên mẫu khác 0. Tính SNR bằng 10 log₁₀ tỉ số tổng năng lượng tín hiệu và sai số.
# = Hai nửa khi nghe lần lượt là sóng gốc và sóng tái dựng. SNR đo sai số dạng sóng, khả năng nghe rõ lời còn phụ thuộc nhiều đặc trưng.
# + Thử ngưỡng 0,05 và 0,25 rồi so số trit 0, SNR và cảm nhận khi nghe.
bai[["076"]] <- function() {
  fs <- 8000
  t <- (0:3999)/fs
  x <- (.3+.1*sin(2*pi*4*t))*sin(2*pi*180*t)
  q <- ifelse(abs(x)<.12,0,sign(x))
  s <- mean(abs(x[q!=0]))
  ve <- s*q
  song <- c(x,rep(0,800),ve)
  r <- list(dem=table(q), SNR_dB=10*log10(sum(x^2)/sum((x-ve)^2)))
  stopifnot(length(unique(q))==3, is.finite(r$SNR_dB), r$SNR_dB>0)
  r
}

# @ 077|Nhận dạng từ khóa bằng DTW|3|BoxSpeech
# ? Chọn “bật” hoặc “tắt” cho một dãy đặc trưng có đoạn bị kéo dài, dùng hai mẫu giả lập.
# > Lập bảng khoảng cách tích lũy giữa hai chuỗi. Mỗi cặp khung tốn trị tuyệt đối chênh lệch đặc trưng.
# > Cho phép đi chéo, ngang hoặc dọc để co giãn thời gian. So tổng chi phí cuối đường cho hai mẫu cùng chiều dài.
# = Dãy gần mẫu “bật” hơn dù có thêm một khung. Đây là minh họa so khớp chuỗi một chiều, chưa phải nhận dạng tiếng nói liên tục.
# + Thử chuỗi xa cả hai mẫu và thêm ngưỡng từ chối. Khi chiều dài mẫu khác nhau, cân nhắc chuẩn hóa theo đường đi.
bai[["077"]] <- function() {
  dtw <- function(x,y) {
    d <- matrix(Inf,length(x)+1,length(y)+1)
    d[1,1] <- 0
    for (i in seq_along(x)) for (j in seq_along(y))
      d[i+1,j+1] <- abs(x[i]-y[j])+min(d[i,j],d[i+1,j],d[i,j+1])
    d[length(x)+1,length(y)+1]
  }
  mau <- list("bật"=c(1,3,2),"tắt"=c(3,1,2))
  d <- vapply(mau,function(z) dtw(c(1,2.9,3,2),z),0)
  r <- list(chon=names(which.min(d)), chi_phi=d)
  stopifnot(r$chon=="bật", abs(min(d)-.1)<1e-9)
  r
}

# @ 078|Giải mã tham lam CTC cho ASR|2|TriNet
# ? Từ nhãn thắng từng khung, khôi phục “ba ba” khi hai lần phát âm được ngăn bởi nhãn trống.
# > Trước tiên gộp các nhãn liên tiếp giống nhau bằng rle. Dấu ∅ là nhãn trống trong bài.
# > Sau đó xóa nhãn trống và ghép các tiếng. Thử đảo thứ tự hai bước để tìm phản ví dụ.
# = Hai tiếng “ba” được giữ lại vì có khoảng trống giữa chúng. Đảo thứ tự sẽ làm mất một tiếng. CTC tham lam cũng có thể khác chuỗi đạt tổng xác suất cao nhất.
# + Thay dãy bằng hai cụm không có nhãn trống giữa chúng. Giải thích vì sao cần nhãn trống cho từ lặp.
bai[["078"]] <- function() {
  x <- c("∅","ba","ba","∅","ba","ba","∅")
  gop <- rle(x)$values
  dung <- gop[gop!="∅"]
  sai <- rle(x[x!="∅"])$values
  r <- c(ket_qua=paste(dung,collapse=" "), dao_buoc=paste(sai,collapse=" "))
  stopifnot(r[1]=="ba ba", r[2]=="ba")
  r
}

# @ 079|WER trên từ ghép tiếng Việt|2|BoxSpeech
# ? Chấm bản chép “sinh viên học tại Bến Tre” khi câu chuẩn là “sinh viên học ở Bến Tre”. So lỗi từ với lỗi tiếng.
# > Dùng cùng quy ước sinh_viên và Bến_Tre cho cả hai bản. Mã hóa mỗi từ phân biệt bằng một ký tự tạm để adist tính khoảng cách trên từ.
# > Chia cho số từ chuẩn. Sau đó tách lại theo tiếng và lặp phép đo với mẫu số mới.
# = Một lần thay trên bốn từ cho WER 25%. Trên sáu tiếng, tỉ lệ khoảng 16,67%. Công bố quy tắc phân đoạn cùng kết quả.
# + Xóa “Bến_Tre” ở bản chép rồi tính lại cả hai. Mở rộng bảng ký tự nếu từ vựng vượt 26 mục.
bai[["079"]] <- function() {
  a <- c("sinh_viên","học","ở","Bến_Tre")
  b <- c("sinh_viên","học","tại","Bến_Tre")
  er <- function(x,y) {
    v <- union(x,y)
    stopifnot(length(v)<=26, length(x)>0)
    ma <- function(z) paste(letters[match(z,v)],collapse="")
    as.numeric(adist(ma(x),ma(y)))/length(x)
  }
  tach <- function(z) unlist(strsplit(z,"_"))
  r <- c(WER=er(a,b),SER=er(tach(a),tach(b)))
  stopifnot(r[1]==1/4, r[2]==1/6)
  r
}

# @ 080|Đo tốc độ STT bằng real-time factor|1|BoxSpeech
# ? Ba bản ghi dài khác nhau được nhận dạng trong bao lâu so với thời lượng âm thanh?
# > Đổi độ trễ từ ms sang giây. Tính real-time factor (RTF) của từng tệp bằng thời gian xử lý chia thời lượng bản ghi.
# > Lấy tổng thời gian chia tổng thời lượng để có RTF chung. Đếm số tệp có RTF vượt 1.
# = Toàn lô có RTF 0,5 nhưng tệp một giây chậm hơn thời gian thực. Cần báo thêm độ trễ riêng cho ứng dụng tương tác.
# + Thêm 300 ms khởi tạo cho mỗi lần mở tệp và so với khởi tạo một lần cho cả lô.
bai[["080"]] <- function() {
  am <- c(1,4,5)
  xu_ly <- c(1200,1800,2000)/1000
  stopifnot(all(am>0))
  rtf <- xu_ly/am
  r <- list(tung_tep=rtf, chung=sum(xu_ly)/sum(am), cham=which(rtf>1))
  stopifnot(r$chung==.5, identical(r$cham,1L))
  r
}

# @ 081|Chuẩn hóa số trước khi đọc thành lời|1|Bila-TTS
# ? Đổi “Phòng 205, mã 05” sang chuỗi có thể đưa vào bộ tổng hợp tiếng nói theo cách đọc từng chữ số.
# > Quy định mã phòng và mã ngắn được đọc từng chữ số. Giữ dữ liệu dạng chuỗi để bảo toàn số 0 đứng đầu.
# > Tìm cụm số bằng biểu thức chính quy, thay từng ký tự bằng tên tiếng Việt rồi chèn lại vào đúng vị trí.
# = Mã 05 được đọc “không năm”. Với số lượng hoặc ngày tháng, cần quy tắc khác theo ngữ cảnh.
# + Thử “05 kg” rồi đề xuất cách phân biệt lượng đo và mã số khi thiết kế đầu vào cho TTS.
bai[["081"]] <- function() {
  x <- "Phòng 205, mã 05"
  so <- c("không","một","hai","ba","bốn","năm","sáu","bảy","tám","chín")
  doc <- function(s) {
    i <- as.integer(strsplit(s,"")[[1]]) + 1
    paste(so[i],collapse=" ")
  }
  m <- gregexpr("[0-9]+",x)
  cum <- regmatches(x,m)[[1]]
  regmatches(x,m) <- list(vapply(cum,doc,"",USE.NAMES=FALSE))
  r <- x
  stopifnot(r=="Phòng hai không năm, mã không năm")
  r
}

# @ 082|Từ CVSS sang âm vị B27-G2P|2|B27-G2P
# ? Tra chuỗi âm vị cho “Toiy iwy tizb Vidf” bằng bốn mục mẫu từ bảng phones.tsv của B27-G2P.
# > Tách mã theo khoảng trắng và chuyển khóa ASCII về chữ thường. Giữ nguyên ký hiệu thanh và dấu phụ của hệ SEA-G2P ở đầu ra.
# > Tra từng mã theo tên, kiểm tra mục thiếu bằng is.na trước khi ghép. So lại số cách đọc với số mã.
# = Bốn mã đều có cách đọc trong mẫu. Ký hiệu ɜ và 6 theo quy ước của bảng, không nên tự diễn giải chúng thành số thứ tự thanh tiếng Việt.
# + Thêm “hocr” và quan sát cờ thiếu. Đối chiếu cách đọc với dữ liệu của B27-G2P rồi bổ sung mục đúng.
bai[["082"]] <- function() {
  bang <- c(toiy="t̪ˈoj",iwy="ˈiɛw",tizb="t̪ˈiɛɜŋ",vidf="vˈiɛ6t̪")
  ma <- strsplit("Toiy iwy tizb Vidf"," ")[[1]]
  am <- unname(bang[tolower(ma)])
  stopifnot(!anyNA(am))
  r <- data.frame(ma,am)
  stopifnot(nrow(r)==4, am[3]=="t̪ˈiɛɜŋ", am[4]=="vˈiɛ6t̪")
  r
}

# @ 083|Độ phủ âm vị và cách xử lý mã lạ|1|bila-g2p
# ? Một bảng phát âm chỉ chứa hai mã trong bốn lượt yêu cầu. Cần bổ sung bao nhiêu mục từ?
# > Dùng bảng con gồm hai cách đọc đã kiểm tra. Đánh dấu từng lượt tra cứu thành công, giữ nguyên vị trí của mã thiếu.
# > Đo cả tỉ lệ theo lượt và theo mã khác nhau. Gom khóa chưa biết để người soạn bổ sung sau.
# = Độ phủ theo lượt là 3/4, theo loại là 2/3 vì hocr lặp hai lần. Chỉ số này đo có mục tra, chưa chấm chất lượng phát âm.
# + Bổ sung mã benb rồi thử một khóa mới ngoài từ điển. Thiết kế cách đánh dấu thay vì im lặng bỏ qua.
bai[["083"]] <- function() {
  bang <- c(hocr="hˈɔ6k",mayj="mˈaɜj")
  x <- c("hocr","mayj","hocr","benb")
  thieu <- is.na(bang[x])
  r <- list(theo_luot=mean(!thieu),theo_loai=mean(unique(x)%in%names(bang)),
            vi_tri=unname(which(thieu)),can_them=unique(x[thieu]))
  stopifnot(r$theo_luot==.75, r$theo_loai==2/3, r$can_them=="benb")
  r
}

# @ 084|Lập lịch âm tiết và khoảng nghỉ|1|Bila-TTS
# ? Với “Xin chào, Việt Nam.”, tạo mốc thời gian từng tiếng và khoảng nghỉ để kiểm tra đồng bộ phụ đề.
# > Gán thời lượng minh họa cho từng tiếng và hai dấu câu. Cộng dồn để tính mốc kết thúc theo ms.
# > Dịch mốc kết thúc một hàng và thêm 0 để có thời điểm bắt đầu. Kiểm tra các đoạn liền nhau, không có khoảng hở ngoài kế hoạch.
# = “Việt” bắt đầu ở 600 ms sau phần nghỉ 150 ms. Đây là lịch đặt tay để kiểm thử đồng bộ.
# + Tăng tốc độ đọc lên 1,25 lần với thời lượng dấu câu giữ nguyên, tính thời điểm bắt đầu mới của “Việt”.
bai[["084"]] <- function() {
  x <- c("Xin","chào",",","Việt","Nam",".")
  ms <- c(200,250,150,240,260,300)
  cuoi <- cumsum(ms)
  dau <- c(0,head(cuoi,-1))
  r <- data.frame(muc=x,bat_dau=dau,ket_thuc=cuoi,nghi=x%in%c(",","."))
  stopifnot(dau[4]==600, all(cuoi-dau==ms), tail(cuoi,1)==1400)
  r
}

# @ 085|Tạo đường cao độ lên và xuống|2|Bila-TTS
# ? Tạo hai âm 0,4 giây có cùng biên độ, một cao dần và một thấp dần để nghe sự khác biệt.
# > Tạo dãy F0 từ 160 đến 240 Hz và dãy đảo ngược. Tích lũy 2πF0/fs thành pha để tần số thay đổi liên tục.
# > Lấy sin của pha và nhân cửa sổ giảm biên ở hai đầu. Chèn khoảng nghỉ 100 ms để tách hai lượt nghe.
# = Hai hướng biến thiên đối nhau có cùng F0 trung bình. Thanh điệu tiếng Việt còn phụ thuộc chất giọng, trường độ và phương ngữ.
# + Thay đường thẳng bằng đường võng đi xuống rồi lên. Không gán nhãn thanh thật khi chưa có người nghe đánh giá.
bai[["085"]] <- function() {
  fs <- 8000
  n <- 3200
  f <- seq(160,240,length.out=n)
  tao <- function(hz) {
    pha <- 2*pi*cumsum(hz)/fs
    .35*sin(pha)*sin(seq(0,pi,length.out=length(hz)))^2
  }
  song <- c(tao(f),rep(0,800),tao(rev(f)))
  r <- c(dau_Hz=f[1],cuoi_Hz=tail(f,1),giay=length(song)/fs)
  stopifnot(all(diff(f)>0), mean(f)==mean(rev(f)), length(song)==7200)
  r
}

# @ 086|Tổng hợp âm hữu thanh bằng họa âm|2|Bila-TTS
# ? Tạo âm thử có tần số cơ bản 180 Hz và năm họa âm với biên độ giảm dần.
# > Tạo cột thứ k bằng sin ở tần số kF0, chia biên độ cho k. Giới hạn tần số cao nhất dưới một nửa tần số lấy mẫu.
# > Cộng các cột rồi chuẩn hóa theo đỉnh để còn khoảng dự phòng. Tính RMS của kết quả cuối cùng.
# = Có năm thành phần từ 180 đến 900 Hz. Sóng điều hòa này minh họa nguồn kích thích, còn thiếu bộ lọc đường thanh quản và âm vị để tạo lời.
# + Giữ cùng đỉnh biên độ rồi so âm chỉ có một thành phần với âm có năm thành phần.
bai[["086"]] <- function() {
  fs <- 8000
  t <- (0:3999)/fs
  f0 <- 180
  k <- 1:5
  stopifnot(max(k)*f0<fs/2)
  m <- vapply(k,function(i) sin(2*pi*i*f0*t)/i,numeric(length(t)))
  x <- rowSums(m)
  song <- .6*x/max(abs(x))
  r <- list(Hz=k*f0,dinh=max(abs(song)),RMS=sqrt(mean(song^2)))
  stopifnot(max(r$Hz)==900, abs(r$dinh-.6)<1e-9, r$RMS<r$dinh)
  r
}

# @ 087|Nối hai đoạn âm bằng crossfade|3|Bila-TTS
# ? Hai đoạn âm ghép thẳng tạo một bước nhảy lớn. Làm trơn vùng nối trong 20 ms bằng cách nào?
# > Lấy 160 mẫu cuối của đoạn đầu và 160 mẫu đầu đoạn sau ở 8 kHz. Tạo trọng số tuyến tính tăng từ 0 tới 1.
# > Trộn hai đoạn với trọng số bù nhau. Đo bước nhảy lớn nhất quanh chỗ ghép rồi kiểm tra chiều dài giảm đúng phần chồng lấn.
# = Vùng nối có bước nhảy nhỏ hơn. Với sóng ngược pha vẫn có thể hụt năng lượng ở giữa nên xem cả RMS.
# + Thử độ dài 5 ms rồi 40 ms. So bước nhảy và độ dài âm cuối trong cả hai trường hợp.
bai[["087"]] <- function() {
  fs <- 8000
  t <- (0:2399)/fs
  a <- .4*cos(2*pi*200*t)
  b <- -.4*cos(2*pi*300*t)
  k <- round(.02*fs)
  w <- seq(0,1,length.out=k)
  noi <- (1-w)*tail(a,k)+w*head(b,k)
  song <- c(head(a,-k),noi,tail(b,-k))
  r <- c(thang=abs(tail(a,1)-b[1]),
         muot=max(abs(diff(c(a[length(a)-k],noi,b[k+1])))))
  stopifnot(r[2]<r[1], length(song)==length(a)+length(b)-k)
  r
}

# @ 088|Phát hiện âm thanh bị cắt đỉnh|2|Bila-TTS
# ? Khi khuếch đại vượt dải chuẩn hóa [−1, 1], có bao nhiêu mẫu bị cắt và cách phòng tránh là gì?
# > Sinh sóng thử vượt mức rồi tạo phiên bản cắt bằng hai phép giới hạn trên và dưới. Đếm mẫu thay đổi trước khi nghe.
# > Từ tín hiệu gốc chưa cắt, giảm hệ số để đỉnh chỉ còn 0,9. Nghe đoạn đã cắt trước rồi đến đoạn giữ hình dạng.
# = Giảm âm lượng sau khi mẫu đã mất đỉnh không phục hồi được hình sóng. Muốn tránh méo phải điều chỉnh mức trước khi giới hạn.
# + Thay biên độ 1,4 bằng 0,8 và xác nhận tỉ lệ bị cắt bằng 0.
bai[["088"]] <- function() {
  fs <- 8000
  x <- 1.4*sin(2*pi*220*(0:3199)/fs)
  cat_dinh <- pmax(-1,pmin(1,x))
  dieu_chinh <- .9*x/max(abs(x))
  song <- c(cat_dinh,rep(0,800),dieu_chinh)
  r <- c(so_mau=sum(x!=cat_dinh),ti_le=mean(abs(x)>1),dinh=max(abs(dieu_chinh)))
  stopifnot(r[1]>0, abs(r[3]-.9)<1e-9, all(abs(song)<=1))
  r
}

# @ 089|Đánh giá cao độ trên các khung hữu thanh|2|Bila-TTS
# ? So sánh đường F0 dự đoán và tham chiếu khi một số khung không có cao độ.
# > Quy ước 0 là vô thanh. Tách lỗi phân loại hữu thanh và vô thanh khỏi sai số F0 trên những khung cả hai đều hữu thanh.
# > Tính sai số theo cent bằng 1200 log₂ tỉ số F0, rồi lấy căn trung bình bình phương trên các khung hợp lệ.
# = Hai trong năm khung sai trạng thái. RMSE cao độ chỉ dựa vào ba khung chung nên cần báo kèm số lượng đó.
# + Nhân mọi F0 dương trong tham chiếu với 2 để tạo dự đoán mới. Kiểm tra sai số đúng một quãng tám.
bai[["089"]] <- function() {
  g <- c(180,200,0,220,190)
  p <- c(180,210,160,0,195)
  ok <- g>0 & p>0
  stopifnot(any(ok))
  e <- 1200*log2(p[ok]/g[ok])
  r <- c(khung=sum(ok),loi_vo_thanh=mean((g>0)!=(p>0)),RMSE_cent=sqrt(mean(e^2)))
  stopifnot(r[1]==3, r[2]==.4, is.finite(r[3]))
  r
}

# @ 090|Thử nghe ghép cặp và điểm MOS|2|Bila-TTS
# ? Cùng năm người nghe đánh giá hai bản đọc A và B theo thang 1 đến 5. Bản nào có điểm ý kiến trung bình cao hơn?
# > Kiểm tra mỗi người cho hai điểm hợp lệ. Tính MOS bằng trung bình điểm từng bản.
# > Lấy hiệu B − A theo người nghe và đếm số thích B, hòa hoặc thích A. Tránh coi hai cột là hai nhóm độc lập.
# = B hơn trung bình 0,4 điểm với hai người thích B và ba người chấm hòa. Dữ liệu giả lập này chỉ minh họa cách tổng hợp.
# + Thiết kế thử nghe ẩn tên hệ thống, đảo thứ tự A/B và giữ cùng mức âm. Xác định đơn vị lấy mẫu lại khi có nhiều câu mỗi người.
bai[["090"]] <- function() {
  a <- c(3,4,3,4,4)
  b <- c(4,4,4,4,4)
  stopifnot(length(a)==length(b),all(c(a,b)%in%1:5))
  d <- b-a
  r <- c(MOS_A=mean(a), MOS_B=mean(b), chenh=mean(d),
         B_hon=sum(d>0), hoa=sum(d==0), A_hon=sum(d<0))
  stopifnot(abs(r[3]-.4)<1e-9, r[4]==2, r[5]==3)
  r
}

# @ 091|Che thông tin liên hệ trong câu tiếng Việt|1|VNIKey
# ? Trước khi đưa một câu giả lập lên màn chiếu, hãy che email và chuỗi số điện thoại liền nhau.
# > Khớp email mẫu và dãy mười chữ số bắt đầu bằng 0. Dùng biên số để tránh cắt một đoạn bên trong mã dài hơn.
# > Thay mỗi loại bằng nhãn riêng. Kiểm tra đầu ra không còn chuỗi liên hệ mẫu, vẫn giữ nguyên phần lời nhắn.
# = Biểu thức chỉ nhận một số dạng quen thuộc. Tên người, địa chỉ, số có dấu cách và thông tin suy ra từ ngữ cảnh vẫn cần được rà soát.
# + Thử số giả có khoảng trắng giữa các nhóm. Lập danh sách trường hợp lọt và trường hợp che nhầm trước khi mở rộng.
bai[["091"]] <- function() {
  x <- "Gửi bài tới lop@example.org hoặc gọi 0000000000."
  y <- gsub("[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}","[EMAIL]",x)
  r <- gsub("(?<![0-9])0[0-9]{9}(?![0-9])","[ĐT]",y,perl=TRUE)
  stopifnot(r=="Gửi bài tới [EMAIL] hoặc gọi [ĐT].", !grepl("@|[0-9]{10}",r))
  r
}

# @ 092|Giảm dữ liệu lưu trong nhật ký STT|1|ViOS
# ? Thiết kế bản ghi chẩn đoán để theo dõi lỗi và độ trễ mà không lưu câu người dùng đọc.
# > Tạo sự kiện bằng dữ liệu giả, gồm cả bản chép và tên tệp. Xác định danh sách nhỏ các trường vận hành thực sự cần dùng.
# > Kiểm tra kiểu và miền giá trị trước khi tạo bản ghi mới từ các trường cho phép. Thêm trường bất kỳ vào đầu vào cũng không làm rộng đầu ra.
# = Nhật ký chỉ còn trạng thái và thời gian đã làm tròn. Dữ liệu tổng hợp vẫn cần chính sách truy cập và thời hạn lưu phù hợp.
# + Thêm trường ghi chú tự do. Kiểm tra nó không xuất hiện trong kết quả và thử một trạng thái ngoài danh sách.
bai[["092"]] <- function() {
  log_gon <- function(x) {
    stopifnot(length(x$status)==1, x$status %in% c("ok","error"),
              is.numeric(x$ms),length(x$ms)==1,is.finite(x$ms),x$ms>=0)
    list(status=as.character(x$status), ms=round(as.numeric(x$ms),-1))
  }
  ev <- list(status="ok",ms=127,loi_doc="Câu minh họa",tep="mau.wav")
  r <- log_gon(ev)
  stopifnot(identical(names(r),c("status","ms")), r$ms==130)
  r
}

# @ 093|Kiểm tra toàn vẹn dữ liệu bằng SHA-256|2|B27
# ? Hai bản của câu “tôi yêu tiếng việt” khác một chữ hoa. Kiểm tra bản nào khớp dấu băm tham chiếu.
# > Chuyển chuỗi thành đúng dãy byte UTF-8, không thêm xuống dòng. Dùng tools::sha256sum trong R từ 4.5 để tính SHA-256.
# > So giá trị đủ 64 ký tự HEX với mốc đã biết. Chỉ in tiền tố để trình bày gọn sau khi so đầy đủ.
# = Chỉ bản viết thường khớp. Dấu băm công khai phát hiện sai khác khi mốc tham chiếu đáng tin, tự nó chưa chứng minh người gửi.
# + Thêm một ký tự xuống dòng và dự đoán kết quả. Tại sao cần phân phối mốc băm qua nguồn đáng tin?
bai[["093"]] <- function() {
  x <- c("tôi yêu tiếng việt","tôi yêu tiếng Việt")
  moc <- "5916b61ea775598c75f6a9e92c544a9830c08e0a74e37fd6f923e9ac911c8abd"
  bam <- function(s) tools::sha256sum(bytes=charToRaw(enc2utf8(s)))
  h <- vapply(x,bam,"",USE.NAMES=FALSE)
  r <- data.frame(cau=x,tien_to=substr(h,1,12),khop=h==moc)
  stopifnot(identical(r$khop,c(TRUE,FALSE)), all(nchar(h)==64))
  r
}

# @ 094|Phân biệt xác thực HMAC và đổi mã|3|B27-PQC-128
# ? Dùng khóa công khai dành riêng cho bài tập để kiểm chứng một thẻ HMAC-SHA-256 của câu CVSS.
# > Với khóa mẫu ngắn hơn 64 byte, đệm 0 cho đủ một khối SHA-256. Theo RFC 2104, băm lớp trong với ipad rồi băm lớp ngoài với opad và kết quả nhị phân bên trong.
# > Đối chiếu đủ 32 byte thẻ với giá trị tham chiếu độc lập. Đổi một chữ hoa rồi tính lại để kiểm tra thẻ có thay đổi.
# = HMAC dùng khóa chung và vẫn để lộ bản rõ. Bài chỉ minh họa công thức với khóa giả, không triển khai chữ ký hậu lượng tử. Ứng dụng thật cần thư viện xác thực đã kiểm định, so thẻ thời gian hằng và quản lý khóa riêng.
# + Dùng thư viện HMAC độc lập trong môi trường thực hành để đối chiếu. Giải thích vì sao không thể thay thẻ bằng mã CVSS.
bai[["094"]] <- function() {
  raw256 <- function(x) {
    h <- tools::sha256sum(bytes=x)
    i <- seq(1,63,2)
    as.raw(strtoi(substring(h,i,i+1),16))
  }
  k <- charToRaw("demo-lop-hoc")
  stopifnot(length(k)<=64)
  k <- c(k,raw(64-length(k)))
  the_mau <- function(x) {
    trong <- raw256(c(xor(k,as.raw(0x36)),charToRaw(enc2utf8(x))))
    ngoai <- raw256(c(xor(k,as.raw(0x5c)),trong))
    paste(as.character(ngoai),collapse="")
  }
  moc <- "c070858339ebc1a73d8dc5a613a7e893336f4ffdcf0254330fa51b42bef5c6be"
  r <- c(goc=the_mau("toiy iwy tizb vidf")==moc,
         doi_chu=the_mau("Toiy iwy tizb vidf")==moc)
  stopifnot(r[1], !r[2])
  r
}

# @ 095|Rà soát nhóm hiếm trước khi chia sẻ ngữ liệu|2|Vcorplus
# ? Bảng câu đã bỏ tên vẫn có tổ hợp lớp và tuổi chỉ xuất hiện một lần. Hãy tìm các nhóm hiếm.
# > Dùng cặp lớp và tuổi làm khóa gần định danh. Đếm số bản ghi cùng khóa cho từng dòng bằng ave.
# > Thử thay tuổi cụ thể bằng khoảng mười năm rồi đếm lại. So số dòng thuộc nhóm dưới hai người ở mỗi phương án.
# = Gom tuổi làm giảm các dòng đơn lẻ trong mẫu. Đây chỉ là phép sàng lọc, nội dung câu hoặc nguồn ngoài vẫn có thể nhận diện người.
# + Thêm trường mã địa bàn rồi đếm lại. Thảo luận khi nào cần bỏ hẳn trường dữ liệu thay vì tiếp tục gom nhóm.
bai[["095"]] <- function() {
  lop <- c("A","A","A","B","B","B")
  tuoi <- c(19,19,18,21,23,23)
  dem <- function(t) ave(rep(1,length(t)),lop,t,FUN=length)
  truoc <- dem(tuoi)
  sau <- dem(tuoi %/% 10)
  r <- c(don_le_truoc=sum(truoc<2),don_le_sau=sum(sau<2),min_sau=min(sau))
  stopifnot(all(r==c(2,0,3)))
  r
}

# @ 096|Phát hiện rò rỉ giữa tập học và kiểm thử|2|Vcorplus
# ? Kiểm tra bản ghi kiểm thử có trùng tài liệu nguồn hoặc trùng câu đã chuẩn hóa với tập học không.
# > So ID tài liệu giữa hai tập trước khi đếm. Tạo thêm khóa văn bản bằng cách thu gọn khoảng trắng và đổi sang chữ thường.
# > Đánh dấu từng điều kiện riêng để biết nguyên nhân. Dùng hợp hai cờ để lập danh sách cần xem lại.
# = Một dòng cùng tài liệu nhưng khác câu, một dòng khác tài liệu lại trùng câu. Chỉ một dòng vượt qua cả hai phép so.
# + Thử thêm câu chỉ khác dấu chấm. Nêu giới hạn của chuẩn hóa mạnh với tên riêng hoặc dấu thanh.
bai[["096"]] <- function() {
  hoc <- data.frame(id=c("d1","d2"),x=c("Tôi học","Đọc sách"))
  thi <- data.frame(id=c("d1","d3","d4"),x=c("Câu khác"," đọc  SÁCH ","Em đi"))
  khoa <- function(x) tolower(gsub("\\s+"," ",trimws(x),perl=TRUE))
  a <- thi$id %in% hoc$id
  b <- khoa(thi$x) %in% khoa(hoc$x)
  r <- data.frame(id=thi$id,trung_nguon=a,trung_cau=b,giu=!(a|b))
  stopifnot(all(which(a|b)==c(1,2)), identical(r$id[r$giu],"d4"))
  r
}

# @ 097|Bootstrap ghép cặp cho hai hệ ASR|3|BoxSpeech
# ? Ước lượng khoảng bất định của chênh lệch tỉ lệ lỗi từ giữa hai hệ trên năm bản ghi giả lập.
# > Mỗi bản ghi có số từ chuẩn và số lỗi của cả hai hệ. Tính chênh lệch micro-WER bằng tổng chênh lệch lỗi chia tổng số từ.
# > Lấy mẫu lại chỉ số bản ghi có hoàn lại 1.000 lần với cùng chỉ số cho hai hệ. Dùng phân vị 2,5% và 97,5% của các chênh lệch.
# = Điểm âm nghiêng về hệ mới. Nếu khoảng còn chứa 0, dữ liệu chưa phân biệt rõ hai hệ. Với câu cùng người nói nên lấy mẫu theo cụm người nói.
# + So với trung bình chênh lệch trên từng câu và giải thích ảnh hưởng của câu dài. Tăng số lần lấy mẫu để xem độ ổn định.
bai[["097"]] <- function() {
  n <- c(5,10,8,6,11)
  a <- c(2,1,2,1,2)
  b <- c(1,2,1,1,1)
  delta <- function(i) sum(b[i]-a[i])/sum(n[i])
  set.seed(27)
  d <- replicate(1000,delta(sample.int(length(n),replace=TRUE)))
  r <- c(delta=delta(seq_along(n)),quantile(d,c(.025,.975)))
  stopifnot(abs(r[1]+.05)<1e-9, r[2]<0, r[3]>=0)
  r
}

# @ 098|Đo chi phí đóng gói B27 thực tế|2|B27
# ? Với “tôi yêu tiếng Việt”, tại sao đổi mã giảm số byte mà tệp B27N lại lớn hơn bản gốc?
# > Đếm byte UTF-8 của CQN và CVSS. Đọc số đo độc lập từ CLI tham chiếu B27 tại 8965d7d, gồm 24 byte đầu vào, 65 byte cả gói và phục hồi đúng.
# > Tách 41 byte tiêu đề của phiên bản B27N này để tìm kích thước phần thân. Dùng kích thước cả gói khi tính tỉ số lưu trữ.
# = Chế độ tự chọn lưu thân 24 byte trên mẫu ngắn. Mã CVSS 18 byte là một phép đo riêng. Không thể lấy 18 cộng 41 để giải thích tệp đã đo.
# + Chạy lại CLI với đoạn lặp 100 lần. Ghi số byte cả gói, kiểm tra bản phục hồi và so tỉ số với mẫu ngắn.
bai[["098"]] <- function() {
  cqn <- "tôi yêu tiếng Việt"
  cvss <- "toiy iwy tizb Vidf"
  byte <- function(x) nchar(enc2utf8(x),type="bytes")
  do <- list(input_bytes=24,container_bytes=65,exact=TRUE)
  stopifnot(do$exact,do$input_bytes==byte(cqn))
  r <- c(CQN=byte(cqn),CVSS=byte(cvss),than=do$container_bytes-41,
         ca_goi=do$container_bytes,ti_so=do$container_bytes/byte(cqn))
  stopifnot(all(r[1:4]==c(24,18,24,65)), r[5]>1)
  r
}

# @ 099|Chấm gợi ý KiFa bằng top-k và MRR|2|kifa
# ? Dùng ba gợi ý đầu từ KiFa cho mỗi tiền tố sinh, tiếng, học, Bến. So độ trúng đầu bảng với độ trúng trong ba vị trí.
# > Các hàng dưới đây được ghi từ lệnh predict tại d53749e. Đặt trước bốn đích minh họa rồi tìm hạng đầu tiên của đích trong từng hàng.
# > Tính tỉ lệ hạng 1, tỉ lệ xuất hiện trong top 3 và trung bình nghịch đảo thứ hạng đến 3. Đích vắng nhận điểm 0.
# = “Kỹ” ở hạng hai sau “học”. MRR@3 đạt 0,875 trên bốn trường hợp chọn sẵn, chưa phản ánh hiệu năng ngoài mẫu.
# + Thay đích “kỹ” bằng “toán” và tính lại cả ba chỉ số. Khi đánh giá thật, chọn đích từ kho độc lập trước khi xem gợi ý.
bai[["099"]] <- function() {
  p <- rbind("sinh"=c("viên","tôi","học"),"tiếng"=c("việt","tôi","học"),
             "học"=c("tiếng","kỹ","tiếp"),"Bến"=c("tre","tôi","học"))
  g <- c("viên","việt","kỹ","tre")
  hang <- vapply(seq_along(g),function(i) match(g[i],p[i,]),integer(1))
  rr <- ifelse(is.na(hang),0,1/hang)
  r <- c(top1=mean(rr==1),top3=mean(rr>0),MRR3=mean(rr))
  stopifnot(all(r==c(.75,1,.875)))
  r
}

# @ 100|Đồ án · từ Quốc ngữ qua trit rồi phục hồi|3|CVNSS4.0
# ? Xây chu trình cho “tôi sẽ học” và một ca kiểm thử “tôi soec học”. So bản đọc mặc định với bản giữ biến thể gốc.
# > Ánh xạ hai câu bằng bảng con đã kiểm tra. Đánh dấu vị trí dùng “soec”, chuyển từng ký hiệu của chuỗi CVSS thành ba trit theo quy ước bài 40 rồi đọc lại mã.
# > Tra ứng viên mặc định, áp dụng các vị trí ngoại lệ và chấm khớp toàn câu trước và sau phục hồi. Kiểm tra cả đơn vị trit lẫn chữ.
# = Hai câu có cùng chuỗi mã nên chỉ một câu khớp khi đọc mặc định. Lưu một ngoại lệ giúp khôi phục cả hai mẫu. Kết quả giới hạn ở bảng con và hai đầu vào này.
# + Mở rộng cho ed, giữ dấu câu, viết hoa và khoảng trắng. Lập bộ thử tách theo tài liệu, báo cả byte ngoại lệ, tỉ lệ khớp và số mã chưa biết.
bai[["100"]] <- function() {
  ma <- c("tôi"="toiy","sẽ"="ses","soec"="ses","học"="hocr")
  doc <- c(toiy="tôi",ses="sẽ",hocr="học")
  abc <- c(letters," ")
  thu <- function(cau) {
    x <- strsplit(cau," ",fixed=TRUE)[[1]]
    y <- unname(ma[x])
    stopifnot(!anyNA(y))
    phu <- which(x=="soec")
    s <- paste(y,collapse=" ")
    d <- match(strsplit(s,"")[[1]],abc)-1
    m <- cbind(d %/% 9,(d %% 9) %/% 3,d %% 3)-1
    trit <- as.vector(t(m))
    stopifnot(all(trit %in% -1:1))
    ve <- matrix(trit,ncol=3,byrow=TRUE)
    chi_so <- drop((ve+1) %*% c(9,3,1))
    ma_ve <- paste(abc[chi_so+1],collapse="")
    stopifnot(identical(ma_ve,s))
    goc <- unname(doc[strsplit(ma_ve," ")[[1]]])
    sua <- goc
    sua[phu] <- "soec"
    data.frame(cvss=s,trit=length(trit),phu=length(phu),
               mac_dinh=identical(x,goc),phuc_hoi=identical(x,sua))
  }
  ds <- c("tôi sẽ học","tôi soec học")
  r <- do.call(rbind,lapply(ds,thu))
  stopifnot(length(unique(r$cvss))==1, mean(r$mac_dinh)==.5, all(r$phuc_hoi), sum(r$phu)==1)
  r
}

rt_lab <- function(id) {
  stopifnot(is.numeric(id), length(id) == 1L, is.finite(id), id == trunc(id),
            id >= 1, id <= length(bai))
  bai[[as.integer(id)]]()
}

if (sys.nframe() == 0L) {
  arg <- commandArgs(trailingOnly = TRUE)
  if (length(arg) != 1L) stop("Dùng Rscript --vanilla 100-bai.R <1..100|all>")
  ids <- if (arg == "all") seq_along(bai) else as.numeric(arg)
  for (i in ids) {
    cat(sprintf("\nBài %03d\n", i))
    print(rt_lab(i))
  }
}
