
# FUMOCA v22 -> v38 final package

This package uses **v22 as the full app base** and overlays the newer viewer stack up to **v38**.

## Included frontend upgrades
- new `viewer.html`
- `public-preview.html`
- `embed/viewer.html`
- newer `js/modules/viewer.js`
- edit engine, hotspot system, capture UI, teaser flow, event mode
- 4D motion modules and motion tracking layer

## Required Supabase steps
Run these SQL files in this order if your project is not already current:
1. `supabase_schema.sql`
2. `SCHEMA_PATCH_UPLOAD_FIELDS.sql`
3. `fumoca_processing_jobs_compat_patch.sql`
4. `supabase_storage_policies.sql`
5. `SUPABASE_V22_TO_V38_FINAL_MIGRATION.sql`

## Required storage buckets
- splat-videos
- splat-files
- thumbnails
- avatars
- preview-videos

## Kaggle environment
Set:
- `SUPABASE_URL`
- `SUPABASE_SERVICE_ROLE_KEY`
- `VIDEO_BUCKET=splat-videos`
- `SPLAT_BUCKET=splat-files`
- `THUMB_BUCKET=thumbnails`
- `PREVIEW_BUCKET=preview-videos`

## Important truth
This package is test-ready for the merged v22 + v38 frontend and base 3D worker.
The newer event/4D/tracking features are included in the UI and metadata flow,
but deeper backend automation for segmentation and true 4D reconstruction still
needs later worker/API upgrades after testing the core product.
