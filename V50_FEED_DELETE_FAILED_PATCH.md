FUMOCA v50 feed delete patch

What changed
- Added owner/admin delete controls directly on feed cards.
- Added a bulk button: Delete my failed uploads.
- Feed now loads your own uploads even when they are failed/private, so failed rows are still manageable.
- Delete now attempts to remove linked storage objects, processing_jobs rows, and the splats row.

Why
- Failed uploads were visible in feed but not manageable from the feed itself.
- The previous feed query favored public/followers rows, which could hide the user's own failed items from deletion workflows.
