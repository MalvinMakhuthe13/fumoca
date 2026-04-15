# FUMOCA Cleanup Engine v1

This patch removes fake black paint layers from the studio workflow and aligns the viewer with the real Fumoca cleanup architecture.

## 1. Better capture before cleanup
- guided capture modes
- coverage heatmap intent
- blur rejection intent
- duplicate frame rejection intent
- subject lock intent

## 2. True cleanup, not fake overlay
- lasso selection
- keep subject
- remove selected
- crop cube with depth
- cleanup stamps stored as recipe inputs

## 3. Multi-layer editing model
- rendered isolate window
- backend splat pruning recipe
- mesh-assisted cleanup path
- print/export path

## 4. Elite editing feel
- direct crop drag handles
- compare mode
- scene presets
- saved variants

## 5. Backend intelligence hooks
- floater detection
- connected-component cleanup
- density pruning
- reflective artifact filtering
- background suppression

## 6. Vertical-specific profiles
- product
- car
- real estate
- person

## 7. Platform pipeline
- save variant recipe
- queue mesh cleanup
- queue print export
- cleaned splat output
- cleaned mesh output
- embed-ready outputs

## Important truth
This viewer now avoids fake visible paint blobs. Real point/gaussian deletion still belongs in the backend worker that consumes the saved cleanup recipe.
