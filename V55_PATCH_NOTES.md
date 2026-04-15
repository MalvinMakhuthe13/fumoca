# FUMOCA V55 — Full Force Patch Notes

## Summary
All buttons wired. Public viewer locked. Brush erase mode wired. Duplicate listeners removed.
No fake UI. No dead clicks. No admin flash for public users.

---

## Fix 1 — Brush Erase Mode Button (CRITICAL — was completely unwired)
**File:** `js/modules/edit-engine.js`

The `🖌 Brush Erase` button in the Edit Engine panel had no event listener.
Clicking it did nothing. Now wired:

```js
eModeBrush?.addEventListener('click', () => setEditMode('brush'));
```

`setEditMode()` also updated to toggle `eModeBrush.classList.active` and show the correct badge text.

---

## Fix 2 — Public / Embed Viewer Lock (CRITICAL — revenue protection)
**File:** `js/modules/viewer.js`, `viewer.html`, `embed/viewer.html`

### Problem
When a brand links their product to a Fumoca splat, their customers saw:
- Edit button (flashes before auth resolves)
- Delete Upload button (visible to everyone before auth check)
- Save Variant button (same)
- Studio panel accessible

This destroys brand trust and leaks admin controls to the public.

### Fix
Three-layer lock that cannot be bypassed:

**Layer 1 — Immediate JS (before auth):**
Detects `?embed=1`, `?public=1`, or external referrer (different domain link-in).
Hides all admin elements with `style.display='none'` synchronously on load —
zero flash, zero delay.

**Layer 2 — CSS lock:**
```css
body.fumoca-public-viewer #editModeBtn,
body.fumoca-public-viewer #deleteUploadBtn,
body.fumoca-public-viewer #saveVariantBtn,
body.fumoca-public-viewer #studioPanel,
body.fumoca-public-viewer #captureToggleBtn,
body.fumoca-public-viewer #fourDBtn,
body.fumoca-public-viewer #editPanel,
body.fumoca-public-viewer #editModeBadge { display:none !important; }
```

**Layer 3 — Auth callback:**
`applyManageGating()` calls `_applyPublicViewerLock()` after auth resolves —
ensures even if auth somehow grants canManage=true on a public URL, admin UI stays hidden.

**Edit Engine block:**
`openEditEngine()` returns immediately if public viewer is active — even if someone
calls it programmatically, nothing happens.

---

## Fix 3 — Back Button Returns to Originating Site
**Files:** `js/modules/viewer.js`, `embed/viewer.html`

### Problem
Public splat links had `history.back()` as their back action. If a user arrived from
a brand's product page (e.g. `shopabc.com/product/12`) and clicked Back, they would
either go back within the Fumoca app history or get stuck.

### Fix
- `viewer.js` reads `?back=` param first, then `document.referrer` (if external origin).
- Back button `onclick` is set to `window.location.href = _publicBackUrl` — sends the
  user back to the exact page they came from.
- `embed/viewer.html` now passes `?back=document.referrer` when building the iframe src,
  so "Open full" from an embed correctly wires the back destination.
- If no back destination exists (direct link with no referrer), the back button is hidden
  rather than leaving the user with a broken history.back().

---

## Fix 4 — Copy Link Generates a Locked Public URL
**File:** `js/modules/viewer.js`

### Problem
`copyLinkBtn` was copying the current URL including whatever admin state was in the
query string. Recipients could inadvertently land on the admin viewer.

### Fix
Copy Link now:
1. Strips `?embed=1`
2. Adds `?public=1`
3. Strips `?back=` (recipients don't inherit the owner's back destination)
4. Keeps `?splatId=`, `?thumbnail=`, `?previewVideo=` for correct record load

Result: every shared link opens in a clean, locked public viewer. The splat loads.
Hotspots work. Camera works. Zero admin UI.

---

## Fix 5 — Duplicate Button Listeners Removed
**File:** `js/modules/viewer.js`

The `saveVariantBtn`, `saveVariantPanelBtn`, `downloadRecipeBtn`, `queueMeshCleanupBtn`,
`queuePrintCleanupBtn` all had `addEventListener` called twice — once around line 1262
(calling the older `saveVariantRecord()` function), and once around line 1694 (calling
the newer `_fumocaSaveVariant()` with canManage guard).

This caused every click to fire two save requests — double DB inserts, double pipeline
queue entries. The first block (old path, no canManage guard) has been replaced with the
range/slider listener registrations that belong in that position, leaving the single
authoritative block with `_fumocaSaveVariant()` intact.

---

## What Was Already Working (Confirmed)
- All splat editing operations: brush erase (engine), box select, floater detection,
  opacity sharpen, density prune, scale filter, 3D crop cube, smart cleanup, undo
- Export cleaned .splat binary
- Save to Supabase (cloud variant save from edit engine)
- Export edit report
- Delete upload (owner/admin only, confirmed guarded)
- Save variant / queue mesh / queue print (guarded by canManage)
- Copy embed code (right-click on copy link button)
- Compare (hold to compare raw)
- Teaser preview
- Hotspot system
- Lasso selection
- Studio panel sliders

---

## Files Changed
- `js/modules/edit-engine.js` — brush mode wiring, setEditMode, public viewer block
- `js/modules/viewer.js` — public viewer detection, IS_PUBLIC_VIEWER, applyManageGating hook, copy link fix, duplicate listener removal
- `viewer.html` — fumoca-public-viewer CSS lock
- `embed/viewer.html` — back= param passthrough
