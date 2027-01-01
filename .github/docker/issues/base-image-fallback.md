Docker workflow: the latest base image breaks the build

**What happened:** the image ${FAILED_STEP} on the latest base image, `${LATEST_BASE}` (${LATEST_OS}). The workflow then built it on the base the previously published image used, `${PREVIOUS_BASE}` (${PREVIOUS_OS}), where it passed, and published that.

**Impact:** users got this release, tested, on the older base. Until this is fixed, the image doesn't follow the latest base, so it misses that base's updates, including security fixes.

**How to fix:**

1. Open the run below and look at the failed build or smoke test step to see what broke on the new base. Typical causes are a package that was renamed or removed, or a library version the app doesn't support yet.
2. Fix the `Dockerfile`, or, if TavernAI itself needs a change to work on the new base, make that change in a new release.
3. Run the workflow by hand (Actions > Docker Image (CPU) > Run workflow) with the newest release tag and "latest" ticked, to check that it passes and publish the image.

If the new base can't be supported for a while, the `base_image` input of a manual run can build on a specific base instead.

This issue closes itself after the next run that builds and passes on the latest base image.

Run: ${RUN_URL}
