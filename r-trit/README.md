# R-Trit v1.0 — Vietnamese Scientific Computing (release candidate 1)
Long Ngo · additive application layer for existing WebR fork; upstream files and license unchanged. New source in this directory GPL-3.0-or-later (consistent with R/WebR distribution); original converter remains private, not licensed here.

## Native and agent
R >= 4.3, Node >= 20; install jsonlite with `Rscript -e "install.packages('jsonlite', repos='https://cloud.r-project.org')"`. On PowerShell set `$env:CVNSS_CONVERTER='C:\path\converter.js'`; Linux/macOS `export CVNSS_CONVERTER=/absolute/path/converter.js`. File must match contract SHA-256; no copying to public repository.

From repo root:
~~~sh
Rscript --vanilla -e 'source("r-trit/core.R",encoding="UTF-8");rt_selftest()'
node r-trit/test.cjs
node r-trit/bridge.cjs audit
node r-trit/bridge.cjs 6 "tôi yêu tiếng việt"
node r-trit/bridge.cjs all
node r-trit/agent.cjs
~~~
Send one line to agent: {"method":"calculate","id":11,"text":"tôi học tôi yêu tiếng Việt"}. Use capabilities for catalog. This is a local JSONL protocol, not MCP or HTTP; no prompt is executed as R. LLM/LLS (small specialist models) can consume numeric results via JSON. No weights trained, no remote model required. Case 21 SER counts whitespace-like letter units; not a word-level Vietnamese segmentation claim. Example 18 is in-sample, example 30 synthetic. All sample inputs and counts are teaching fixtures, not corpus benchmarks.

## Web / ViOS
Build WebR using upstream instructions or provision a trusted complete WebR release dist (including webr.mjs, workers and Wasm files). Copy contents of dist into r-trit/studio/runtime/ (do not commit binaries). Serve repository over localhost or HTTPS; from repo root: python -m http.server 8000 --bind 127.0.0.1. Open http://localhost:8000/r-trit/studio/. Browser needs WebAssembly exceptions and supported worker/channel; if runtime requires COOP/COEP use upstream server configuration. Runtime files must all be available locally for offline mode. Select converter file locally for cases 6,7,8,12. Browser output is R dput text inside JSON, native output structured JSON. ViOS integration is a launcher URL contract, no ViOS repo mutation or device verification.

## Ecosystem
- B27 and KiFa: local CLI integration, exact reviewed README commit pin and clean tracked checkout enforced. Run `node r-trit/integrations.cjs kifa /path/to/kifa sinh` or `node r-trit/integrations.cjs b27 /path/to/B27 "tôi yêu tiếng Việt"`. Install/build upstream as documented. Not yet exercised here.
- Vcorplus: verify original shards using its pinned verifier, then `source("r-trit/core.R"); source("r-trit/corpus.R"); rt_corpus("/path/shard.jsonl.gz","segmented",1000)`. Never merge train/test; keep licenses, attribution and source hash. No full 20M run.
- Student, Tokenizer, TriNet: compare exported prediction strings/logits and metrics; no token ID or weight format interchange without explicit ABI. ViOS: local tool integration only.
- Base27 digit math per unified ecosystem registry; abstract digits not an alphabet assignment. CRT108 math not a linguistic validity rule. CQN original is retained, CVNSS canonical decode can differ; candidate list is only exposed for a single input code word.
- R packages for optional future analysis: quanteda, Matrix, data.table, arrow, duckdb, ggplot2. No dependency claims or package installation inside the core.

## Acceptance gates
Public CI: native base R self-test, JSON bridge smoke and JS syntax; matrix Windows/macOS/Linux. Private converter test must be run with authorized local dependency. Before stable tag: browser E2E on self-hosted runtime, real B27/KiFa CLI integration, dataset audit, held-out LLM/LLS evaluation, version-lock package/runtime, memory/latency measurements, license review. No claimed stable certification or speed advantage. R floating point parity uses algorithm-specific tolerance, not bit-for-bit across platforms.

## Paired LLM/LLS evaluation
Export each model's CQN prediction into JSONL (`id`, `reference`, `baseline`, `candidate`), one unique ID per held-out example. Run `Rscript r-trit/model-eval.R r-trit/fixtures/predictions.jsonl`. Reports micro SER/CER, exact match and fixed-seed paired bootstrap CI on delta. Replace the synthetic fixture with licensed document-disjoint test predictions; this evaluator does not run model inference or verify split integrity. Record model/tokenizer revision and dataset manifest outside the predictions file. Use document-level resampling for correlated records.
