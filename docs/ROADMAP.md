# Roadmap

Rule: one stage per chat session. Finish, tick boxes, commit, then start a fresh session for the next stage.

## Stage 0: Setup and risk spike (do first)
- [x] Install Xcode (App Store, free, ~10 GB). Open it once and accept the license.
- [x] `git init` + first commit (safety net / undo for everything)
- [x] Put 10-20 COPIES of sample files in `~/Documents/Gallra-TestPhotos/` (CR3 from R5, 3FR from X2D II, a few already rated). Never test on originals.
- [x] Spike A: extract embedded preview from CR3 and 3FR, time it
- [x] Spike B: read and write a rating inside a COPY of each format; verify image data unchanged; test that Finder/Lightroom/Phocus see it
- [x] Decide: in-file writing OK per format? (owner decision, see PROJECT.md)
- [x] Hello-world Xcode project + `GallraCore` package builds

## Stage 1: Design (Claude Design)
- [x] Style direction, colors, type, spacing, key screens (grid, viewer, compare); save in `docs/DESIGN.md`

## Stage 2: Engine foundation
- [x] Models, FolderBrowser, Catalog (SQLite), PreviewService with caching + prefetch, tests

## Stage 3: Core app shell
- [x] Sidebar + favorites, tabs, thumbnail grid with magnify slider, single-photo viewer, keyboard navigation

## Stage 4: Cull actions
- [x] Star rating (keys 1-3, 0 to clear), rating write, filters, move-to-Rejected with undo, "move all unrated" action (files with no rating field count as unrated)

- [x] Camera-info filters (aperture, shutter, ISO, focal length; exact value or from/to) in a Filters popover; EXIF read in the background for the whole folder

## Stage 5: Compare
- [x] Side-by-side with linked zoom and pan

## Stage 6: Scene grouping
- [x] Vision feature prints + time clustering, group UI

## Stage 7: Polish and ship
- [x] Performance pass on thousands of files, large-monitor layout, app icon (scrolling feel and wide-window look still to check by hand)
- [x] Sparkle updates, release build, GitHub Releases (v1.0 published), first-launch instructions

## Stage 8: More file formats
- [x] JPG/JPEG, TIFF (8/16 bit) and DNG are listed, previewed and read (`PhotoFormat`)
- [x] Rating write for files without a rating field: safe ImageIO rewrite with backup + verify (`RatingRewriter`), tested on generated JPG/TIFF 8/16 bit
- [x] Tested on COPIES of real samples: camera JPG, 8-bit and 16-bit TIFF (ImageIO rewrite), Lightroom DNG (ImageIO cannot write DNG, so the rating goes into the XMP padding: same file size, nothing else moves)
- [x] Added HEIC/HEIF, Sony ARW, Nikon NEF, Fujifilm RAF, Canon CR2, Olympus ORF, Panasonic RW2: listed, previewed, filtered
- [x] Fujifilm RAF rating write tested on copies of real X-T5 files (rating lives in XMP inside the embedded JPEG; Gallra reads it from there)
- [ ] Rating write is blocked for ARW, NEF, CR2, ORF, RW2, HEIC until tested on real files (`PhotoFormat.ratingWriteTested`)

## Stage 9: Focus peaking (mockup approved)
- [x] Engine: `FocusPeaking` in `GallraCore/Focus` (blur, Laplacian edges, threshold, overlay image) + tests on sharp/flat/blurry images
- [x] Viewer: toggle button + `P` key (F is the filmstrip), overlay on the single-photo view
- [x] Overlay stays aligned and crisp when zooming and panning (zoomed in, only the visible area is re-analysed at full detail after a short pause)
- [x] Not needed (owner decision): compare-view overlay, sensitivity slider and colour picker. Peaking stays viewer-only, middle sensitivity, red
- [x] Tried on real photos and approved by owner (preview-based; RAW-accurate peaking at 100% is a possible later add-on)

## Stage 10: Clipping warnings (mockup approved)
Two separate viewer toggles, each remembered: **S** Shadows (crushed blacks, blue fill) and **H** Highlights (blown whites, green fill). Based on the embedded JPEG preview, so a guide, not a RAW verdict.
- [x] Engine: `ClippingWarning` in `GallraCore/Focus` (all channels >= 250 = blown, all <= 5 = crushed, lone pixels ignored) + tests on generated images
- [x] Viewer: Shadows and Highlights chips + `S` / `H` keys, overlays on the single-photo view, can be on together with peaking
- [x] Try on real photos

## Stage 11: Clipping from the RAW data
Shadows/Highlights read the real sensor data (Apple's RAW decoder, tone curve off) instead of the JPEG preview; JPEG preview stays as instant first result and fallback. Peaking stays on the preview.
- [x] Engine: RAW reader in `ClippingWarning` (reduced size ~2048 px; RAW formats only, `PhotoFormat.isRaw`), tested on CR3/3FR/RAF/DNG samples
- [x] Calibrate thresholds against sample photos (owner judged: 250 / 5 look right)
- [x] Viewer: RAW overlay computed in background, cached, replaces the JPEG one when ready
- [x] Tried on real photos and approved by owner

## Stage 12: External drives and multi-select (mockup approved)
- [x] Engine: external drive detection in `GallraCore/Folders` + tests
- [x] Sidebar: "External Drives" section, live on connect/disconnect; grayed-out favorites; tabs say when their drive is gone
- [x] Grid: clear selection outline, selected count, Shift-click range from first photo, Compare off with more than two
- [ ] Try with a real SD card and external disk

## Stage 13: Compare with filmstrip (mockup approved)
- [x] Engine: slot swap rule `ComparePair` + tests
- [x] Compare: filmstrip with 1 / 2 markers, click to change the active pane, C also exits
- [x] Compare: file name on the image hides after 1 s without mouse movement (the viewer's info box keeps it)
- [x] Owner tries it on real photos

## Later (do not build yet)
- Remote companion server + mobile apps
