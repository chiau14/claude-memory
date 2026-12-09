---
name: project-facodec-mmofusion
description: "Replacing/augmenting MMoFusion's WavLM audio feature with FACodec disentangled embeddings on BEAT; now migrated to a new Blackwell server"
metadata:
  node_type: memory
  type: project
  originSessionId: d810541d-1531-44f3-a816-3faf04cf02ea
  modified: 2026-10-14T08:01:10.344Z
---

Retraining MMoFusion (speech-driven gesture generation, diffusion) from scratch on BEAT English v0.2.1, swapping/augmenting the WavLM audio feature with FACodec's disentangled prosody+content embeddings.

**Full project context lives in `/data1/chiau_jc/MMoFusion-main/HANDOFF.md`** (also at `/homes/chiau_jc/MMoFusion-main/HANDOFF.md` on the old server) — read that first; it has the experiment matrix, file locations, code modifications, pitfalls and the prioritised next steps. This memory is only the orientation layer.

## Where things live (as of 2026-10-14)
- Migrated from old server (`biiclab`, single RTX 6000 Ada 49GB) to new server `biiclab-GIGABYTE-STP999` — **2× RTX PRO 6000 Blackwell (sm_120), 96GB each**, driver CUDA 13.2. SSH: `ssh -p 6699 chiau_jc@202.39.11.1`.
- Data/code: `/data1/chiau_jc/` on the new server. Home is still `/homes/chiau_jc` (conda envs live there).
- Working env on Blackwell: **`mmofusion3.10`** (Python 3.10, torch 2.11.0+cu128). The old `mmofusion3.7` (Python 3.7 / torch 1.10.1+cu111) **cannot run on Blackwell** — Python 3.7 is a hard blocker for torch 2.x.

## The one finding that governs everything else
**FID oscillates violently between adjacent checkpoints of the same training run — up to 78× between steps 4000 apart.** Measured across 12 evaluations (6 checkpoints × 2 configs). Within-run spread swamps the differences between experimental configs, so **no single-checkpoint comparison in this project is currently trustworthy**, including the headline "WavLM+drop0.6 = 0.57 beats +FACodec = 9.82". Diagnosing the cause (prime suspect: FGD feature dimension vs only 692 samples making the covariance estimate unstable) is priority 1 before any new experiment.

## Other established findings
- Linear probe: WavLM features are 70% speaker-identifiable, FACodec z_p+z_c only 9.54% (chance 3.33%) → FACodec's disentanglement does work on BEAT. Script: `process/probe_speaker_info.py`.
- Identity reaches the model through **two independent channels**: the explicit speaker one-hot (which the 60% dropout closes) and the audio features (which it does not touch). See [[feedback-mmofusion-dropout-mechanism]].
- val_loss correlates poorly with generation quality — `best.pt` is not the best-FID checkpoint.
- FACodec VC on BEAT: reconstruction clean, timbre transfer genuinely works (verified on a 0.3Hz-pitch-gap pair), but the Redecoder module itself adds hoarseness. Limits are on the decoder side, which this project never uses.

## How the user works
Asks to confirm before file/code changes. Prefers verified claims over speculation — has repeatedly caught unverified inferences, so check before asserting. See [[feedback-facodec-env-setup]] for environment pitfalls.
