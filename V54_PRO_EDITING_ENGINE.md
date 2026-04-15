# V54 Pro Editing Engine

## What changed
- Added **Brush Erase** mode to the integrated live viewer editor.
- Upgraded click selection to prefer visible front-most gaussians near the cursor.
- Added **Smart cleanup pass** for floaters, ghost splats, halo splats, and far-outliers.
- Added **3D crop cube** workflow:
  - select subject
  - build cube from selection
  - delete outside cube or inside cube
- Kept feed deletion out of the public feed.

## New editing workflow
1. Open a splat in the main viewer.
2. Open Edit Engine.
3. Use **Brush Erase** to paint away outer haze.
4. Use **Smart cleanup** for a stronger first pass.
5. Box select the main subject.
6. Build a **3D crop cube** from that selection.
7. Delete outside cube for a tighter subject isolation.
8. Export cleaned splat or save cleaned variant.

## Notes
- Brush erase is depth-biased toward front-most projected gaussians.
- Crop cube is a real 3D axis-aligned volume built from selected gaussian positions.
- This version avoids fake overlay-only cleanup and edits the actual gaussian masks in memory.
