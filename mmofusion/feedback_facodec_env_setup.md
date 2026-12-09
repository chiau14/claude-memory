---
name: feedback-facodec-env-setup
description: Environment pitfalls hit installing FACodec (naturalspeech3_facodec) for the MMoFusion feature-swap project
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d810541d-1531-44f3-a816-3faf04cf02ea
  modified: 2026-08-28T08:46:25.967Z
---

Two known env issues when setting up FACodec (`/homes/chiau_jc/Facodec/naturalspeech3_facodec`), already fixed once in conda env `facodec` (Python 3.10):

1. `pyworld` imports `pkg_resources`, which newer `setuptools` (>=81, e.g. 83.0.0) no longer ships. Fix: `pip install "setuptools<81"` after `pip install .` (the package install tends to pull setuptools back up, so re-check/re-pin if it breaks again).
2. `huggingface_hub` is used by `test.py` but missing from `setup.py`'s `install_requires` — install it manually: `pip install huggingface_hub`.

**Why:** Both caused `python test.py` to fail on first run in a fresh env; neither is FACodec-specific misconfiguration, just gaps in its packaging.

**How to apply:** Whenever (re)building the `facodec` conda env or a new one for this project (see [[project-facodec-mmofusion]]), apply both fixes as part of setup rather than debugging from scratch. FACodec and MMoFusion must stay in separate conda envs — FACodec pins `librosa==0.10.1`, MMoFusion's requirements pin `numpy==1.19.5`; they only interoperate via `.npy` files on disk.
