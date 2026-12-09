---
name: feedback-mmofusion-dropout-mechanism
description: "Where the 60% identity dropout actually lives in MMoFusion's code, and the two separate channels identity reaches the model through"
metadata:
  node_type: memory
  type: project
  originSessionId: d810541d-1531-44f3-a816-3faf04cf02ea
  modified: 2026-10-14T08:01:24.110Z
---

In MMoFusion, the "drop0.6" experiments are driven by a **hardcoded value in the model's forward pass**, not by config:

```python
# model/mmofusion.py:168
embed_style = self.mask_cond(self.style_embed(style_m), force_mask=force_mask, prob=0.6).unsqueeze(0)
```

**Why:** no saved training config anywhere records `cond_mask_prob: 0.6` (the highest ever is 0.2), which made the drop0.6 runs untraceable until the hardcoded `prob=` argument was found in a backup copy of the file. The `prob` argument overrides `self.cond_mask_prob` entirely for that call site.

**How to apply:**
- `prob` matters **only during training** — `mask_cond` masks behind `elif self.training and prob > 0.`, so at inference (`model.eval()`) the value is irrelevant. Empirically confirmed: `prob=0.6` and `prob=None` produced bit-identical FID (0.572261891641304).
- `cfg_sampler.py:14` asserts `cond_mask_prob > 0`, so the config value must stay nonzero (0.1 is fine) even when `prob` overrides it.
- Identity reaches the model through **two independent paths**, and the dropout only closes one: `y['style']` (speaker one-hot → `embed_style`, masked) and `y['audio']` (contains WavLM, whose features are 70% speaker-identifiable → `WavEncoder`, **never masked** — the `_mask_cond` call for audio is commented out at line 173). This is why swapping to FACodec features helped on top of dropout: it closes the second channel.
- What gets zeroed is the **fused identity×emotion vector** (an einsum outer product at line 164), not pure identity — both signals vanish together.

See [[project-facodec-mmofusion]] for the full project and `HANDOFF.md` in the repo for everything else.
