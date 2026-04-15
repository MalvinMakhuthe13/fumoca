# FUMOCA V57 — What's Fixed & What's New

## Bug Fixes

### 413 Upload Error — FIXED
Large splat PLY files (>40 MB) were being rejected by Supabase with a 413 "Payload Too Large" error.
Root cause: the kaggle worker used a simple single-shot `.upload()` call.
Fix: `upload_file()` now uses TUS resumable chunked upload (6 MB chunks) for files ≥40 MB — the same
protocol the frontend already uses for videos. `MAX_PLY_MB` raised from 45 → 400 MB.

### Delete System — FIXED (was completely broken in V56)
`deletePostRecord` and `deleteFailedUploadsForCurrentUser` were called but never defined.
Now fully implemented: cleans storage files, deletes processing_jobs row, deletes splat row,
animates card out, removes from memory.

---

## New Features

### 🧱 3D Print Studio (Mesh Engine)
Full browser-based point-cloud → print-ready mesh. Better than Meshmixer for this workflow.

**Reconstruction pipeline:**
- Voxel size control (0.003–0.08)
- Laplacian smoothing (0–14 passes)
- QEM decimation (keep 5–100% of triangles)
- Advanced hole filling (boundary loop fan-fill)
- Non-manifold edge repair
- Scale to real-world mm (longest-axis targeting)
- Hollow shell mode (configurable wall thickness)
- Overhang overlay (red highlight of steep angles)

**Sculpt tools:**
- Smooth, Sharpen, Fill Holes Now, Fix Manifold Now
- Undo stack (12 steps)
- Toggle mesh visibility

**Auto Repair:**
One-click: fill holes + repair manifold + smooth → slicer-ready

**Printability checker:**
- Score 0–100 + Grade A/B/C/D
- Watertight check
- Overhang % detection
- Thin wall detection
- Non-manifold edge count
- Size in mm (X × Y × Z)
- Actionable warnings + suggestions

**Export formats — all slicer-ready:**
- STL binary (Cura, PrusaSlicer, Bambu, Simplify3D)
- 3MF (Bambu Studio / PrusaSlicer native)
- OBJ + vertex colours (Blender, Fusion 360, Meshmixer)
- PLY mesh (MeshLab, CloudCompare, 3D Builder)

**Access:** 🧱 Mesh button in the splat editor toolbar

---

### 🔊 Sound Engine (Ambient Audio)
Attach background audio to any splat. Viewers hear it when they open the splat.

**Editor (🔊 Sound button):**
- Attach audio URL (.mp3 / .ogg / .wav)
- Set volume + loop
- Preview button
- Save to Supabase (`splats.ambient_audio_url` column)

**Viewer:**
- 🔊 Sound button appears in topbar only when audio is attached
- Click to play / stop
- Fades in on play, fades out on stop
- Browser-policy compliant (starts on first user gesture)

**SQL required (run once):**
```sql
ALTER TABLE public.splats
  ADD COLUMN IF NOT EXISTS ambient_audio_url     text,
  ADD COLUMN IF NOT EXISTS ambient_audio_volume  float DEFAULT 0.35,
  ADD COLUMN IF NOT EXISTS ambient_audio_loop    boolean DEFAULT true;
```

---

### Feed Manage Menu
- ⋯ button on every post you own (owner/admin only)
- Dropdown: Edit in Editor · Delete this splat
- Delete All My Splats (N) button at bottom of feed
- Delete Failed button
- All deletes fully clean storage + DB records

---

## Files Changed
```
kaggle/fumoca_kaggle_worker.py      PATCHED — TUS upload, MAX_PLY_MB=400
js/modules/mesh-engine.js           NEW — full print studio engine
js/modules/sound-engine.js          NEW — ambient + spatial audio
js/modules/splat-edit-engine.js     PATCHED — full print studio panel appended
js/modules/feed.js                  REPLACED — delete fixed, manage menu
feed.html                           PATCHED — delete-all + delete-failed buttons
viewer.html                         PATCHED — 🔊 Sound button + sound wiring script
V57_AMBIENT_AUDIO_SCHEMA.sql        NEW
```
