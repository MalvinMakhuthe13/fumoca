FINAL POLISH LAYER
- Public teaser now has a stronger first-3-seconds transition: poster blur resolves into the object, particle cloud fades down, and video reveal is delayed for a cleaner splat-to-solid feel.
- Viewer now emits a subtle stage pulse when masks/cleanup change so edits feel more immediate, even before deeper renderer-level work.
- Auto-capture motion is smoother and more cinematic with staged push-ins instead of a flatter two-step move.

# FUMOCA v36 — Splat Capture + Full Experience Bundle

## What's new vs v35

### NEW — splat-capture.js
Real `canvas.captureStream()` + `MediaRecorder` recording engine.
- Finds the live GaussianSplats3D renderer canvas automatically (tries renderer.domElement, stageHost canvas, stage canvas in order)
- Records the splat as it transitions from particle cloud → sharp solid — this is the hook video
- Configurable FPS (24 / 30 / 60) and duration (4–12s)
- Exports WebM (VP9 → VP8 → basic WebM fallback)
- `uploadToSupabase(bucket, recordId)` uploads the video blob and patches `preview_video_url` on the splat record
- `autoCaptureOnLoad()` can be called to auto-record when the viewer fires `fumoca:viewerReady`
- Exposes `window._fumocaSplatCapture` and `window._fumocaLastCapture`

### NEW — capture-ui.js
Owner-only floating capture panel.
- Appears as "⏺ Capture" button in topbar (only for owner/admin)
- Panel: duration selector, FPS selector, record/stop, snapshot (PNG), share, upload to cloud, download
- Progress bar during recording
- In-panel video preview after capture
- Non-owners: panel hidden, record/upload buttons hidden
- Wires to `fumoca:permissionsReady` / `fumoca:permissionsUpdated`

### PATCHED — viewer.js
Added `_fumocaExposeCaptureBridge()`:
- Polls the viewer instance after mount to find the renderer canvas
- Sets `window._fumocaCaptureCanvas` so `splat-capture.js` records the right canvas
- Clears the polling interval once canvas is found (max 12s)

### PATCHED — viewer.html
- Added `<button id="captureToggleBtn">⏺ Capture</button>` to topbar (hidden for non-owners)
- Added `<script type="module">` tags for `splat-capture.js` and `capture-ui.js`
- Fixed toggle button to use persistent listener (not `once:true`)

## What is REAL in this bundle (not scaffolding)

| Feature | Status |
|---|---|
| Permission gating (owner/admin only) | ✅ Real — checks profiles table + record ownership |
| Hotspot fly-to (Three.js lerp) | ✅ Real — 950ms lerp animation on camera + controls |
| Nested splat overlays | ✅ Real — iframe embed/viewer.html with splat URL |
| Tour autoplay | ✅ Real — setTimeout loop through hotspots |
| Supabase hotspot persistence | ✅ Real — saves to `splats.metadata.hotspots` |
| Edit engine (select/delete/export) | ✅ Real — binary parser, in-memory mask, .splat export |
| Variant save (recipe) | ✅ Real — saves to `splat_variants` table or downloads JSON |
| Capture engine | ✅ Real — MediaRecorder on live canvas |
| Capture upload | ✅ Real — Supabase storage upload + record patch |

## What still requires your renderer internals

- True per-Gaussian hide-in-renderer-without-reload (needs GaussianSplats3D to expose a visibility buffer — not in the public API yet)
- Exact world-space raycast onto splat geometry (approximated via camera plane intersection — close but not pixel-perfect)

## Files

```
viewer.html                        ← patched (capture button + script tags)
js/modules/viewer.js               ← patched (canvas bridge)
js/modules/splat-capture.js        ← NEW
js/modules/capture-ui.js           ← NEW
js/modules/hotspot-pro.js          ← unchanged from v35 (solid)
js/modules/edit-engine.js          ← unchanged from v35
js/modules/camera-engine.js        ← unchanged from v35
js/modules/fumoca-platform.js      ← unchanged from v35
js/modules/analytics.js            ← unchanged from v35
js/modules/mobile.js               ← unchanged from v35
js/modules/performance.js          ← unchanged from v35
embed/viewer.html                  ← unchanged from v35
```

## Deploy

Drop all files into your existing FUMOCA project structure.
No other pages or SQL changes required.
The capture video, once uploaded, is stored at `preview-videos/{splatId}/preview.webm`
and automatically set as `preview_video_url` on the splat record.


## v36.1 additions in this patched bundle
- Added `public-preview.html` for non-engine viewers: a clean public teaser page that plays the captured splat-to-solid video when available, or falls back to a synthetic splat-style transition from the thumbnail.
- Added teaser-mode routing to `embed/viewer.html` so `?mode=teaser` or `?teaser=1` loads the public teaser instead of the full interactive viewer.
- Exposed `window._fumocaPublicTeaserUrl`, `window._fumocaPreviewVideoUrl`, and `window._fumocaThumbnailUrl` from `viewer.js` so the preview/share layer can reuse the right media without extra lookup work.
- Goal: make FUMOCA previews usable for people who are not inside the live viewer engine, while still preserving the interactive viewer for full exploration.


AUTO-CAPTURE UPDATE
- Owner/admin sessions now auto-generate a teaser preview video when a splat has no saved `preview_video_url`.
- The auto-generated video is uploaded to the `preview-videos` bucket and written back to the splat record.
- Public users can then open `public-preview.html?id=...` or `embed/viewer.html?id=...&mode=teaser` and see the recorded teaser instead of only the synthetic fallback.
- Use `?autocap=1` to force a regeneration attempt, or `?autocap=0` to suppress it on a given load.


## Final perception pass
- Added stage freeze overlay during renderer refreshes so edit previews feel closer to instant and hide reload flicker.
- Upgraded hotspot anchor picking to sample multiple depth planes around the live target for tighter 3D placement.
- Upgraded camera motion to a curved cinematic path with softer settle at the end.
- Added pipeline-status illusion messaging so cleanup/queue actions feel continuous instead of abrupt.
- Tightened teaser timing for a more consistent first 3 seconds in public previews.


## Engine perfection follow-up
- Tightened renderer refresh masking so edit preview reloads feel closer to instant instead of visibly reloading.
- Upgraded hotspot world-anchor picking with sphere-first locking plus deeper multi-plane fallback for less drift.
- Upgraded camera motion to use a curved path, soft overshoot, and settle for more cinematic tours and teaser capture.
- Smoothed queued processing messaging so cleanup / retry flows feel less abrupt to the operator.
- Strengthened public preview timing so the first 2–3 seconds land with a cleaner splat-to-solid reveal.


## Event Mode patch
- Added `js/modules/event-mode.js` to activate fast event-oriented flow when `?mode=event` or event-flavored record metadata is present.
- Added `js/modules/ai-cleanup.js` for quick auto-clean preset selection and pipeline queue hooks.
- Added `js/modules/transition-engine.js` for stronger video-to-splat reveal handling, including public teaser reuse.
- `public-preview.html` now supports `?mode=event` and updates copy/transition behavior for event-style public links.
- Viewer keeps working for cars, real estate, products, and standard scenes; Event Mode layers on top rather than replacing the existing flow.


## v38 Motion Tracking Layer
- Added `js/modules/motion-tracking.js` for lightweight browser-side step/trace extraction from motion videos.
- Added a new **Track** tab inside the 4D Capture panel so dance, fitness, sports, and tutorial flows can extract motion steps from the same uploaded clip.
- Tracking results can be mapped onto motion states and persisted into `splats.metadata.motion_tracking`.
- Viewer now initializes the motion-tracking overlay when tracking metadata exists on the current record.
- This is a practical learning/tracing layer now, with a clean upgrade path later to MediaPipe or backend joint tracking without changing metadata shape.


Merged into full v22->v38 final package for testing. See FINAL_V22_TO_V38_UPGRADE_GUIDE.md and SUPABASE_V22_TO_V38_FINAL_MIGRATION.sql.
