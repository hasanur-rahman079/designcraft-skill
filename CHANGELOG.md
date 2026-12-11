# Changelog

All notable changes to **designcraft-skill** will be documented in this file.
This project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-11

### Added
- Documented exact anchor vs. UTF-8 byte-offset ordering (`style.*` → external links → reverse-order `anchor.create` → internal prose links).
- Documented exact text-frame height fitting via `object.fit` (`fitFrameToContent`) + `document.inspect` bounds inspection.
- Documented native Booktabs table pattern (`table.convertFromText` captured `$<idx>.table` ID, `style.cell.*`, `table.options`, `table.setCell`).
- Documented custom section page numbering (`layout.section`), 0-based `--page N` PNG export, raw SVG rasterization for strict PDF/X-4, and near-white JPEG logo background cleaning.

## [1.0.0] - 2026-12-08

### Added
- Initial public release of the general-purpose `designcraft` AI agent skill (`SKILL.md`).
- `scripts/launch-designcraft.sh` helper to start DesignCraft with `--control 7979` and wait for readiness.
- Documented production DesignCraft CLI rules: UTF-8 byte offsets, `\ue000` auto page numbers, keep options, right-to-left inline `anchored.insert`, CMYK swatches, sRGB ICC profiling for strict PDF/X-4 compliance, and internal/external PDF hyperlinks.
