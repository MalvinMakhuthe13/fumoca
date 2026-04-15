FUMOCA v53 safe v52 patch

What changed
- Removed upload deletion controls from the public feed.
- Added upload management and failed-upload bulk delete to Profile.
- Replaced unsafe gzip-rename PLY compression with safe in-format PLY reduction only.
- Kept the smaller iteration count and reliability defaults from v52.

Why
- Feed delete controls were unsafe for flow and too easy to misunderstand in a public feed context.
- Gzipping a .ply and renaming it back to .ply could break playback because the viewer would receive compressed data with a plain PLY name.
