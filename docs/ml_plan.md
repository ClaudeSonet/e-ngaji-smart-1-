# ML Plan — Tajwid Detection PoC

Goal: Detect tajwid/articulation errors from recitation audio and provide per-ayat scoring and highlights.

Components:
- Data: labeled audio corpus with per-phoneme/transcription + tajwid error annotations. Start with collecting user submissions (consent), synthetic data augmentation.
- STT/Alignment: Use Whisper or Google STT for transcript; apply forced-alignment (Montreal Forced Aligner or MFA-like approach) to get phoneme timings.
- Feature extraction: mel-spectrograms, pitch, energy, duration features per phoneme.
- Model: fine-tune Wav2Vec2/Whisper encoder + classification head for phoneme error detection; or sequence labeling (CTC/Transformer) to align expected vs actual tokens.
- Rule engine: detect mad length (duration heuristics), ghunnah (nasal energy/pitch features), idgham/ikhfa by comparing expected assimilation occurrences.
- Serving: Cloud inference (Cloud Run/TensorFlow Serving) for accuracy; consider TFLite for on-device offline scoring later.

PoC Steps:
1. Define annotation schema and collect 500+ labeled submissions.
2. Build pipeline: audio -> STT -> align -> extract features -> label errors.
3. Train small model and evaluate.
4. Integrate output into app via Firestore results field.

Notes: Privacy & parental consent required for minors. Start cloud-based inference for MVP.
