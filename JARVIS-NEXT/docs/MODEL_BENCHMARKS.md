# MODEL_BENCHMARKS.md

Status: **Benchmarks have NOT been run.** This file defines the method and holds empty result tables. All numbers in section 2 are third-party or vendor claims, kept only as reference. Do not make routing decisions from them.

## 1. Why this file exists

You asked for measurements of memory, speed, reasoning, tool-calling and structured output on your own M1 / 8 GB. The preparation session ran in a cloud sandbox and has no access to your Mac, so it could not measure anything. The first model session (Phase 2) runs the harness described here.

## 2. Reference claims (unverified, not ours)

| Claim | Source | Trust |
|---|---|---|
| Qwen3.5 2B ~2.7 GB, 4B ~3.4 GB (Ollama artifact sizes) | third-party Go TUI README (pkg.go.dev local-agent) | Medium; confirm with `ollama list` |
| Gemma 4 E2B on Ollama is 7.2 GB, Q4_K_M, 5.12B params incl. embeddings | ollama.com/library/gemma4:e2b | High (primary), but check the tag you pull |
| Gemma 4 E2B Q4_0 weights ~2.9 GB; E4B ~4.5 GB | ai.google.dev Gemma docs | High (primary), excludes KV cache |
| Gemma 4 E2B on a MacBook Pro M4 via LiteRT-LM: ~42 tok/s CPU, ~160 tok/s GPU, peak ~0.7-1.6 GB | developers.google.cn LiteRT-LM page | High (primary) but different chip, different runtime |
| MiniCPM5-2B average 53.9 vs 51.1 for the best larger model in its comparison set | MiniCPM model card | Vendor-reported |
| A prompt-engineered Qwen3.5-4B scored 99-100% on a tool-routing benchmark (BFCL subset) | a community Hugging Face card | Low; self-reported, narrow task |
| One local voice assistant reports ~1.95 s median end-of-speech to first audio on an 8 GB M2 | cwilson-111/jarvis README | Low-Medium; reproduce before relying |
| Ollama MLX preview roughly 1.6x prefill / ~1.9x decode on one machine; reportedly needs 32 GB+ in the preview | dev.to (secondary) | Low; irrelevant to 8 GB until measured |

## 3. Candidates

| ID | Model | Runtime | Identifier | Download needed? |
|---|---|---|---|---|
| M1 | Qwen3.5 2B | Ollama | `qwen3.5:2b` | Already installed |
| M2 | Qwen3.5 4B | Ollama | `qwen3.5:4b` | Already installed |
| M3 | Llama 3.2 (tag TBD) | Ollama | from `ollama list` | Already installed |
| M4 | Gemma 4 E2B | Ollama (smallest viable tag) or MLX 4-bit | to be chosen after checking tags | **Yes, needs your approval** (3-7 GB) |
| M5 | MiniCPM5-2B | Ollama via community GGUF, or MLX 4-bit | `hf.co/...` GGUF or `mlx-community`-style MLX build | **Yes, needs approval** (size unverified) |
| M6 | Best of M1-M5 | MLX Swift in-process | model-specific | Yes, needs approval; only if Ollama is the bottleneck |
| M7 | Apple on-device Foundation Model | `FoundationModels` | system model | No download; requires Apple Intelligence |

Rule: **verify each identifier exists on the runtime before pulling.** Do not assume a model exists in every runtime.

## 4. Metrics and how each is measured

| Metric | Method | Tool |
|---|---|---|
| Resident memory | RSS of the runtime process after load and after a 4k-token prompt; plus system `memory_pressure` before/after. Record swap-in/out | `ollama ps`, Activity Monitor / `vm_stat`, `memory_pressure` |
| Cold load time | time from request to first token with model not resident | harness timer |
| Time to first token (TTFT) | streaming, p50/p95 over 20 runs | harness |
| Decode speed | tokens/s from the runtime's own counters, p50/p95 | Ollama response stats |
| Reasoning quality | fixed 40-item set: arithmetic, multi-step logic, planning, instruction following. Scored by exact answer or rubric | harness |
| Tool-calling reliability | 60 prompts against 12 synthetic tool schemas, including ambiguous and no-tool-needed cases. Score: correct tool, valid arguments (schema-validated), no hallucinated tool, correct abstention | harness |
| Structured output accuracy | 40 prompts requiring a JSON plan matching a fixed schema; score schema-valid rate and field-correct rate; test with and without constrained decoding where the runtime supports it | harness |
| Thermal / sustained | 10-minute loop; watch tokens/s drop | harness |
| Under load | Same tests while Safari with ~10 tabs and Xcode are open (realistic 8 GB pressure) | manual |

Settings that must be recorded with every row: model tag/digest, quantisation, context size (`num_ctx`), thinking on/off, temperature, runtime version, macOS version, free memory at start.

Seeds and test sets are committed to `Tests/Hardware/Fixtures/` once Phase 2 starts (not before).

## 5. Pass thresholds (proposed, adjust after first data)

| Requirement | Threshold for the default model |
|---|---|
| Fits with other components | Resident model + runtime ≤ 3.0 GB at `num_ctx` 4096, **no sustained swap** during a 10-minute session |
| First token | p50 ≤ 1.5 s warm; ≤ 8 s cold |
| Decode | ≥ 15 tokens/s |
| Tool selection | ≥ 90% correct on the 60-prompt set; 0 hallucinated tool names after validation + one retry |
| Structured output | ≥ 95% schema-valid after validation + one repair retry |

A model that fails memory fits only as an "on-demand escalation" model (loaded, used, unloaded).

## 6. Results (to be filled by Phase 2)

### 6.1 Memory and speed

| Model | Tag/digest | Quant | num_ctx | Resident GB | Swap seen? | Cold load s | TTFT p50 s | tok/s p50 | Notes |
|---|---|---|---|---|---|---|---|---|---|
| Qwen3.5 2B | | | 4096 | NOT RUN | | | | | |
| Qwen3.5 4B | | | 4096 | NOT RUN | | | | | |
| Llama 3.2 | | | 4096 | NOT RUN | | | | | |
| Gemma 4 E2B | | | 4096 | NOT RUN | | | | | |
| MiniCPM5-2B | | | 4096 | NOT RUN | | | | | |
| MLX Swift (best model) | | | 4096 | NOT RUN | | | | | |
| Apple Foundation Model | n/a | n/a | n/a | NOT RUN | | | | | |

### 6.2 Quality

| Model | Reasoning /40 | Tool selection /60 | Hallucinated tools | Schema-valid /40 | Field-correct /40 |
|---|---|---|---|---|---|
| Qwen3.5 2B | NOT RUN | NOT RUN | | | |
| Qwen3.5 4B | NOT RUN | NOT RUN | | | |
| Llama 3.2 | NOT RUN | NOT RUN | | | |
| Gemma 4 E2B | NOT RUN | NOT RUN | | | |
| MiniCPM5-2B | NOT RUN | NOT RUN | | | |

## 7. Routing signals the orchestrator may use (ties to ARCHITECTURE.md)

Measured per request; **model-reported confidence is not used**.

1. Output parses against the expected schema (yes/no).
2. Tool name exists in the Capability Registry.
3. Arguments pass type and range validation.
4. Repair retries needed (0, 1, 2).
5. Agreement between two independent samples for risky steps (self-consistency).
6. Token-level probabilities **if** the runtime exposes them [A: not verified for Ollama, check in Phase 2].
7. Latency and memory pressure at call time.
8. Historical success rate per task class from the Activity Log, after Action Verifier outcomes.
9. Context length versus the model's reliable window.

## 8. Decision log hooks

Results will set: default model (D-004), escalation model (D-005), whether MLX Swift is worth the dependency (D-006), and whether Apple Foundation Models becomes a provider (D-007).
