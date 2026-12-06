Docker workflow: test model not found, image not published

**What happened:** none of the URLs in `MODEL_URLS` worked, and searching Hugging Face found no file matching the SHA-256 checksums in `MODEL_SHA256S`.

**Impact:** the run failed and the image was not published. The smoke test loads a tiny model to check that the bundled llama.cpp libraries and their dependencies (such as `libgomp`) work, and it cannot run without one.

**How to fix:** in `.github/workflows/docker.yml`:

1. Find a small GGUF model that TavernAI can load (around 1 MB, such as `stories260K.gguf` from llama2.c, or another tiny Llama-architecture model).
2. Add its download URL to `MODEL_URLS`, pinned to a fixed revision (`https://huggingface.co/<owner>/<repo>/resolve/<revision>/<file>`).
3. Add its SHA-256 (`sha256sum <file>`) to `MODEL_SHA256S`.
4. Run the workflow by hand (Actions > Docker Image (CPU) > Run workflow) for the release that failed, to check that the model loads and publish the image.

This issue closes itself after the next run that finds the model.

Run: ${RUN_URL}
