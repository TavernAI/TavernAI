Docker workflow: the test model's pinned URLs no longer work

**What happened:** none of the URLs in `MODEL_URLS` worked, so the workflow searched Hugging Face and found an identical copy of the test model (same SHA-256) at:

${MODEL_URL}

**Impact:** none yet. The image was still tested and published. But the search is only a fallback: if it stops finding a copy, the smoke test fails and new images are not published until `MODEL_URLS` is fixed.

**How to fix:** in `.github/workflows/docker.yml`, replace the broken URL in `MODEL_URLS` with the copy that was found, pinned to a fixed revision:

```
${PINNED_URL}
```

This issue closes itself after the next run that downloads the model from one of the pinned URLs.

Run: ${RUN_URL}
