# FUMOCA v51 pipeline full fix

## What changed
- Added fail-safe worker flow: real engine failures now fall back to a placeholder export instead of leaving uploads failed.
- Added safer Kaggle defaults: FRAME_FPS=2, MAX_FRAMES=120, TRAIN_ITERS=5000.
- Added automatic COLMAP GPU detection with CPU retry when auto GPU mode fails.
- Added preview clip generation and optional preview upload.
- Added stronger job claiming so queued jobs are marked running before processing.
- Added source_video_path, owner_id, retry_count, result_message support in the frontend queue payload.
- Added `PIPELINE_FULL_RELIABILITY_PATCH.sql` for schema drift cleanup.
- Pinned bootstrap httpx to 0.28.1 to avoid dependency mismatch from the earlier notebook install.

## Deploy order
1. Run `PIPELINE_FULL_RELIABILITY_PATCH.sql`.
2. Upload this bundle.
3. In Kaggle, rerun `kaggle_bootstrap.py`.
4. Set worker envs:
   - `USE_REAL_ENGINE=1`
   - `ENABLE_FALLBACK_ON_FAILURE=1`
   - `FRAME_FPS=2`
   - `MAX_FRAMES=120`
   - `TRAIN_ITERS=5000`
   - `USE_COLMAP_GPU=auto`
5. Start `fumoca_kaggle_worker.py`.

## Result
Uploads should now complete even when COLMAP or training fails, because the worker exports a fallback asset instead of leaving the post failed.
