# R-Trit · Giáo trình 100 bài

**Long Ngo** · [Mở lớp thực hành](https://xulytiengviet.github.io/R-Trit/) · [Tải PDF](https://xulytiengviet.github.io/R-Trit/r-trit/hoc/100-bai.pdf) · [Tải tệp R](https://xulytiengviet.github.io/R-Trit/r-trit/hoc/100-bai.R) · [Studio](https://xulytiengviet.github.io/R-Trit/r-trit/studio/)

## Ngôn ngữ V và R-Trit

**R + Vlang + CVNSS4.0 + Base27** · [Xem đặc tả và chạy ví dụ](https://xulytiengviet.github.io/ngonnguV/dac-ta.html) · [Thử cùng bài 040 bằng V](https://xulytiengviet.github.io/ngonnguV/#bai-040) · [Cài lõi Vlang và kiểm tra kết quả](vlang/README.md)

Mỗi bài R có một bài V cùng số. V dùng cú pháp CVNSS4.0 và biên dịch sang R. Bản Linux có thể chọn Vlang cho trit, đếm ID, RMS và khoảng cách sửa theo lô. Sinh viên vẫn học được toàn bộ 100 bài với R hoặc WebR.

## Lộ trình học

| Chương | Bài | Bài tập trọng tâm | Mã nguồn đối chiếu |
|---|---|---|---|
| 1 | [001–010](https://xulytiengviet.github.io/R-Trit/#bai-001) | Đếm tiếng, n-gram, CVSS, 27 trạng thái, CRT108 | [CVNSS4.0](https://github.com/xulytiengviet/CVNSS4.0), [B27](https://github.com/xulytiengviet/B27) |
| 2 | [011–020](https://xulytiengviet.github.io/R-Trit/#bai-011) | Entropy, lượng tử hóa, Markov, Viterbi, perplexity | [KiFa](https://github.com/xulytiengviet/kifa), [TritCore](https://github.com/xulytiengviet/TritCore) |
| 3 | [021–030](https://xulytiengviet.github.io/R-Trit/#bai-021) | SER, CER, F1, Brier, khoảng tin cậy, kiểm định | [Student](https://github.com/xulytiengviet/Student), [llmpdf](https://github.com/xulytiengviet/llmpdf) |
| 4 | [031–040](https://xulytiengviet.github.io/R-Trit/#bai-031) | Unicode, HEX, va chạm mã, hoán vị và đóng gói trit | [Thuật toán Long](https://github.com/xulytiengviet/thuattoanlong), [Tokenizer](https://github.com/xulytiengviet/Tokenizer) |
| 5 | [041–050](https://xulytiengviet.github.io/R-Trit/#bai-041) | Tách từ, quy hoạch động, khôi phục dấu, BPE | [VinKey](https://github.com/xulytiengviet/vinkey), [VNIKey](https://github.com/xulytiengviet/VNIKey) |
| 6 | [051–060](https://xulytiengviet.github.io/R-Trit/#bai-051) | POS, CoNLL-U, NER, BIO, trích quan hệ, Cohen κ | [Vcorplus](https://github.com/xulytiengviet/Vcorplus) |
| 7 | [061–070](https://xulytiengviet.github.io/R-Trit/#bai-061) | TF-IDF, PPMI, SVD, Word2Vec, phân loại cảm xúc | [TriNet](https://github.com/xulytiengviet/TriNet), [NLP2026](https://github.com/xulytiengviet/NLP2026) |
| 8 | [071–080](https://xulytiengviet.github.io/R-Trit/#bai-071) | STT/ASR, RMS, FFT, F0, DTW, CTC, WER, RTF | [BoxSpeech](https://github.com/xulytiengviet/BoxSpeech) |
| 9 | [081–090](https://xulytiengviet.github.io/R-Trit/#bai-081) | TTS, âm vị, cao độ, họa âm, nối tiếng và MOS | [Bila-TTS](https://github.com/xulytiengviet/Bila-TTS), [B27-G2P](https://github.com/xulytiengviet/B27-G2P), [Bila-G2P](https://github.com/xulytiengviet/bila-g2p) |
| 10 | [091–100](https://xulytiengviet.github.io/R-Trit/#bai-091) | Dữ liệu cá nhân, SHA-256, HMAC, rò rỉ dữ liệu, bootstrap, đồ án | [ViOS](https://github.com/xulytiengviet/ViOS), [B27-PQC-128](https://github.com/xulytiengviet/B27-PQC-128) |

## Cách thực hành

1. Chọn bài và ẩn lời giải để dự đoán kết quả. Tìm theo số, tên hoặc từ khóa không dấu. Dấu hoàn thành được lưu ở trình duyệt theo số bài. Mã sửa chỉ giữ trong lần mở trang, hãy tải tệp riêng để giữ thay đổi.
2. Đọc từng bước và chạy mã. Lần chạy đầu cần tải [WebR 0.6.0](https://docs.r-wasm.org/webr/latest/downloading.html) từ r-wasm.org. WebR dùng kênh PostMessage. Nút dừng đóng máy R của trang. Chỉ chạy mã bạn hiểu.
3. Thử một đầu vào khác. Điều kiện stopifnot kiểm tra giả thuyết về ví dụ ban đầu. Đổi điều kiện tương ứng và ghi lại lý do nếu muốn kiểm chứng giả thuyết mới.
4. Với bài 71–76 và 85–88, nghe thử sau khi chạy và tải WAV mono PCM 16 bit. Các dạng sóng được tạo bằng R. Phần STT/TTS dạy từng bước xử lý tín hiệu và chấm kết quả trên dữ liệu nhỏ, không chạy mô hình giọng nói hoàn chỉnh.
5. Với bài 100, hãy nộp mã, mô tả quy tắc tách từ, ví dụ phản chứng, cùng bảng đo độ khớp gốc và dung lượng gồm dữ liệu phụ. Giữ nguyên bản quyền và tách tài liệu huấn luyện khỏi kiểm thử khi mở rộng.

Từ thư mục gốc của kho, dùng R từ 4.5 với UTF-8. Riêng 100 bài học dùng các gói đi kèm R. Phiên bản này có tools::sha256sum dùng ở bài 93 và 94.

~~~sh
Rscript --vanilla r-trit/hoc/100-bai.R 42
Rscript --vanilla r-trit/hoc/100-bai.R all
~~~

Trong RStudio, mở đúng thư mục chứa tệp, gọi source("100-bai.R", encoding="UTF-8") rồi rt_lab(42). Tệp PDF có 10 nhóm dấu trang và mỗi bài có liên kết về trang chạy.

## Nguồn và phạm vi

- Phân nhóm chủ đề tham khảo [awesome-nlp](https://github.com/keon/awesome-nlp). Các câu và bảng đếm nhỏ được soạn cho lớp học. Không dùng các điểm số minh họa để quảng bá chất lượng sản phẩm.
- [Công thức Chữ Việt Nhanh](https://chuvietnhanh.sourceforge.net/TomGonCongThucCVNSS.htm) và [dự án CVNSS4.0](https://github.com/xulytiengviet/CVNSS4.0). Các cặp ví dụ, ứng viên và lựa chọn mặc định đã đối chiếu với converter 5.0.0-audit-safe. Mã có thể đa nghĩa. Ví dụ ses nhận “sẽ” và “soec”, lựa chọn mặc định là “sẽ”. Hệ số dịch, bảng chữ cái a…z kèm khoảng trắng của bài 40, 100 và quy cách đóng gói bài 39 chỉ là quy ước của từng bài.
- Tham khảo [UD Vietnamese VTB](https://universaldependencies.org/treebanks/vi_vtb/index.html), [CoNLL-U](https://universaldependencies.org/format.html), [Mikolov và cộng sự](https://arxiv.org/abs/1310.4546), [CTC của Graves và cộng sự](https://www.cs.toronto.edu/~graves/icml_2006.pdf). Các nhãn UD, BIO minh họa do bài học đặt.
- [OWASP Logging](https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html), [SHA-256 trong R](https://stat.ethz.ch/R-manual/R-devel/library/tools/html/sha256sum.html), [RFC 2104](https://www.rfc-editor.org/rfc/rfc2104), [RFC 4231](https://www.rfc-editor.org/rfc/rfc4231.html). Bài HMAC dùng khóa giả công khai để học công thức. Hoán vị và đổi mã không bảo mật nội dung.
- Bài 82–83 dùng một số cách đọc từ [phones.tsv](https://github.com/xulytiengviet/B27-G2P/blob/41c727e6f26df0cf50de259ace1e0553fe2646f5/data/phones.tsv) theo hệ ký hiệu SEA-G2P. Bài 98–99 dùng kết quả mẫu ghi từ CLI B27 và KiFa ở phiên bản trong [contract.json](contract.json). Các đường dẫn khác là gợi ý đọc mã. Xem giấy phép riêng trước khi dùng dữ liệu hoặc mã của từng kho.

## Tái lập và bảo trì

Nguồn chính là [100-bai.R](hoc/100-bai.R). Mỗi hàm độc lập trả về r, đi kèm sáu dòng mô tả cho trình đọc. Khi thay nội dung, chạy các lệnh dưới đây sau khi cài jsonlite. Mở trang qua máy chủ HTTP rồi chọn Hướng dẫn → In toàn bộ 100 bài để cập nhật bản PDF nếu thay bài.

~~~sh
node r-trit/hoc/check.mjs --write
Rscript --vanilla r-trit/hoc/check.R --write
node r-trit/hoc/check.mjs
Rscript --vanilla r-trit/hoc/check.R --compare
python -m http.server 8000 --bind 127.0.0.1
~~~

Bản mẫu dùng R 4.5.0 trên Linux, mặc định in bảy chữ số có nghĩa. Kiểm tra chặt bằng --compare có thể khác khoảng trắng giữa các nền tảng. Có thể chạy thêm node r-trit/hoc/check.mjs --webr nếu môi trường Node có gói webr@0.6.0. Để đối chiếu với ba kho cục bộ đã tin cậy và đúng phiên bản, chạy lệnh sau.

~~~sh
node r-trit/hoc/verify-ecosystem.mjs /path/B27 /path/kifa /path/B27-G2P
~~~

## R-Trit 1.1 RC · Technical notes

Long Ngo · Application code under GPL-3.0-or-later. See the [repository license](../LICENSE.md). The private converter is not distributed. Inter and Source Serif 4 are bundled under their respective SIL Open Font Licenses in [hoc/fonts](hoc/fonts).

## Native and agent
R >= 4.5, Node >= 20; install jsonlite with `Rscript -e "install.packages('jsonlite', repos='https://cloud.r-project.org')"`. On PowerShell set `$env:CVNSS_CONVERTER='C:\path\converter.js'`; Linux/macOS `export CVNSS_CONVERTER=/absolute/path/converter.js`. File must match contract SHA-256; no copying to public repository.

From repo root:
~~~sh
Rscript --vanilla -e 'source("r-trit/core.R",encoding="UTF-8");rt_selftest()'
node r-trit/test.cjs
node r-trit/bridge.cjs audit
node r-trit/bridge.cjs 6 "tôi yêu tiếng việt"
node r-trit/bridge.cjs all
node r-trit/agent.cjs
~~~
IDs 1–30 retain the original operations, including the private converter requirement for 6, 7, 8 and 12. IDs 31–100 use fixed examples with an empty text field, e.g. node r-trit/bridge.cjs 100. In native R, source both core.R and hoc/100-bai.R for the extended rt_case interface. The public textbook is independent and uses verified example pairs.

Send one line to agent: {"method":"calculate","id":11,"text":"tôi học tôi yêu tiếng Việt"}. Use capabilities for catalog. This is a local JSONL protocol, not MCP or HTTP; no prompt is executed as R. LLM/LLS (small specialist models) can consume numeric results via JSON. No weights trained, no remote model required. Case 21 SER counts whitespace-like letter units; not a word-level Vietnamese segmentation claim. Example 18 is in-sample, example 30 synthetic. All sample inputs and counts are teaching fixtures, not corpus benchmarks.

## Web / ViOS
For fully local browser use, provision the browser distribution of a trusted WebR release, not the Node-specific npm entry point (including webr.mjs, workers and Wasm files). Copy contents of dist into r-trit/studio/runtime/ (do not commit binaries). Serve repository over localhost or HTTPS; from repo root: python -m http.server 8000 --bind 127.0.0.1. Open http://localhost:8000/?local or http://localhost:8000/r-trit/studio/?local. Without ?local the course uses WebR 0.6.0 from the official CDN on demand. On GitHub Pages, Studio also uses the CDN. On a self-hosted site, Studio prefers a local browser build when available. Browser needs WebAssembly exceptions and supported worker/channel; if runtime requires COOP/COEP use upstream server configuration. Runtime files must all be available locally for offline mode. Select converter file locally for cases 6,7,8,12. Browser output is R dput text inside JSON, native output structured JSON. ViOS integration is a launcher URL contract, no ViOS repo mutation or device verification.

## Ecosystem
- B27 and KiFa: local CLI integration, exact reviewed README commit pin and clean tracked checkout enforced. Run `node r-trit/integrations.cjs kifa /path/to/kifa sinh` or `node r-trit/integrations.cjs b27 /path/to/B27 "tôi yêu tiếng Việt"`. Install/build upstream as documented. See the reproducible lookup and container checks for lessons 98–99.
- Vcorplus: verify original shards using its pinned verifier, then `source("r-trit/core.R"); source("r-trit/corpus.R"); rt_corpus("/path/shard.jsonl.gz","segmented",1000)`. Never merge train/test; keep licenses, attribution and source hash. No full 20M run.
- Student, Tokenizer, TriNet: compare exported prediction strings/logits and metrics; no token ID or weight format interchange without explicit ABI. ViOS: local tool integration only.
- Base27 digit math per unified ecosystem registry; abstract digits not an alphabet assignment. CRT108 math not a linguistic validity rule. CQN original is retained, CVNSS canonical decode can differ; candidate list is only exposed for a single input code word.
- R packages for optional future analysis: quanteda, Matrix, data.table, arrow, duckdb, ggplot2. No dependency claims or package installation inside the core.

## Acceptance gates
Public CI: native base R self-test, JSON bridge smoke and JS syntax; matrix Windows/macOS/Linux. Private converter test must be run with authorized local dependency. Remaining work before any stable SDK claim includes dataset audit, held-out LLM/LLS evaluation, version-lock package/runtime, memory/latency measurements, license review. No claimed stable certification or speed advantage. R floating point parity uses algorithm-specific tolerance, not bit-for-bit across platforms.

## Paired LLM/LLS evaluation
Export each model's CQN prediction into JSONL (`id`, `reference`, `baseline`, `candidate`), one unique ID per held-out example. Run `Rscript r-trit/model-eval.R r-trit/fixtures/predictions.jsonl`. Reports micro SER/CER, exact match and fixed-seed paired bootstrap CI on delta. Replace the synthetic fixture with licensed document-disjoint test predictions; this evaluator does not run model inference or verify split integrity. Record model/tokenizer revision and dataset manifest outside the predictions file. Use document-level resampling for correlated records.
