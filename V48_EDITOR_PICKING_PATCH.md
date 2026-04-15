FUMOCA v48 editor picking patch

What changed
- Replaced the live viewer edit-engine projection math with Three.js camera projection for accurate screen-to-splat picking.
- Improved click selection so it prefers frontmost visible Gaussians near the cursor instead of missing or grabbing the wrong depth cluster.
- Improved box selection to use the same projection path as click selection.
- Reduced global pointer swallowing so drag/select feels more stable and does not fight the rest of the page when idle.
- Kept the no-auto-refresh behavior already present in the viewer-integrated edit engine.

Why this matters
The old MVP math in the viewer edit engine could drift away from the actual visible splat view, which makes clicks and drag boxes feel broken even when the splat itself renders fine. The new projection path uses a real Three.js camera and projects each Gaussian through that camera before hit testing.

Expected result
- Clicking outside noise should now select the visible front cluster near the cursor more reliably.
- Drag-box selection should catch what is visually inside the box more consistently.
- Deleting selected splats should now affect the intended outer noise much more often.
