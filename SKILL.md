---
name: designcraft
description: >-
  Drive DesignCraft for publishing and page-layout design using designcraft-cli
  connected to a live DesignCraft GUI window on --control 7979 (or headlessly
  when needed). Trigger whenever the user works on DesignCraft, page layout,
  publishing design, magazines, books, brochures, journals, flyers, IDML, or
  print-ready PDF/X documents.
---

# DesignCraft Publishing Workflow (`designcraft-cli` + `--control 7979`)

Drive **DesignCraft** directly via `designcraft-cli` connected to a live DesignCraft window running with `--control 7979`, or headlessly for deterministic batch layout and print-ready PDF/X-4 export.

## Paths & Constants

- **GUI app binary:** `/Applications/DesignCraft.app/Contents/MacOS/DesignCraft`
- **CLI binary:** `/Applications/DesignCraft.app/Contents/MacOS/designcraft-cli`
- **Default live control port:** `7979` (`127.0.0.1:7979`)
- **Launch helper:** [scripts/launch-designcraft.sh](./scripts/launch-designcraft.sh)

## Standard Workflow

### 1. Ensure DesignCraft is listening on port `7979`
Test the live connection first (note: localhost connections require running outside any network sandbox):

```bash
"/Applications/DesignCraft.app/Contents/MacOS/designcraft-cli" app document.list
```

If it returns `Connection refused`, launch DesignCraft with `--control 7979` using the helper:

```bash
bash "<SKILL_DIR>/scripts/launch-designcraft.sh"
```

### 2. Discover exact command parameters before executing
Most commands silently ignore unknown parameter names. Always verify exact parameter names first (these run locally without needing localhost access):

```bash
"/Applications/DesignCraft.app/Contents/MacOS/designcraft-cli" commands <filter>
"/Applications/DesignCraft.app/Contents/MacOS/designcraft-cli" describe <command.id>
```

Useful prefixes among the 570+ commands:
- **Documents & Pages:** `file.*`, `document.*`, `layout.*`, `guide.*`, `layer.*`, `book.*`, `toc.*`
- **Frames & Typography:** `frame.*`, `text.*`, `type.*`, `style.*`, `story.*`, `font.*`, `table.*`, `list.*`, `footnote.*`, `endnote.*`
- **Graphics & Color:** `object.*`, `path.*`, `line.*`, `place.*`, `swatch.*`, `color.*`, `strokeStyle.*`, `transform.*`, `flex.*`
- **Links & Navigation:** `anchor.*`, `hyperlink.*`, `xref.*`, `bookmark.*`, `anchored.*`
- **Checks & Output:** `document.inspect`, `preflight.run`, `ink.separations`, `file.exportPdf`, `file.exportIdml`, `file.exportEpub`, `file.package`

### 3. Drive the live window (or run headlessly)
- **Single live command:**
  ```bash
  "/Applications/DesignCraft.app/Contents/MacOS/designcraft-cli" app --port 7979 <command.id> '<json-params>'
  ```
- **Multi-step batch script (preferred for building layouts cleanly):**
  ```bash
  # Live window:
  "/Applications/DesignCraft.app/Contents/MacOS/designcraft-cli" script --connect 7979 /path/to/layout.dcscript
  # Headless build + save + export:
  "/Applications/DesignCraft.app/Contents/MacOS/designcraft-cli" script /path/to/layout.dcscript --save out.designcraft --export out.pdf
  ```
  - Supports JSON command arrays or one command per line (`command.id {"param": 1}`), `#` / `//` comments, and step result references (`"$0.id"`, `"$last.story"`, `"${0.id}"`).
  - Use `\n` for new paragraphs, `\u2028` for forced line breaks, `\t` for tabs.

### 4. Inspect & Visually Verify Every Publishing Iteration
1. **Structural check:** Run `document.inspect` and `preflight.run` (target: `0 errors, 0 warnings`).
2. **Visual check:** Export PNG preview(s) via `designcraft-cli run --in doc.designcraft --scale 1.5 --all-pages ./preview` and visually inspect every page for margins, alignment, typography, and clipping/overset.
3. **Print PDF check:** Export tagged PDF/X-4 (`--pdf-options '{"standard":"x4","tagged":true}'`) and validate with:
   ```bash
   "/Applications/DesignCraft.app/Contents/MacOS/designcraft-cli" validate-pdf output.pdf
   ```

### 5. Key DesignCraft CLI Gotchas & Best Practices
- **UTF-8 byte offsets:** `text.select` uses UTF-8 byte offsets, not character counts (`len(s.encode("utf-8"))`).
- **Auto page numbers on `A-Parent`:** Insert `\ue000` (Private Use Area U+E000) in a parent text frame.
- **Widow/orphan protection:** Use `keepWithNext: 2`, `keepLinesTogether: true`, `keepFirst: 2`, `keepLast: 2`, and `keepAllLines: true` (for references/entries that must not split across pages).
- **Inline anchored icons (e.g. ORCID badges):** Glue with narrow no-break space `\u202f` and insert via `anchored.insert` (`position: "inline"`) from **right-to-left** (highest byte offset down) so earlier offsets never shift.
- **Strict PDF/X-4 compliance:** Define all swatches in CMYK (`{c, m, y, k}`), rasterize RGB SVGs at 5× scale, and embed the macOS sRGB ICC profile (`sips -m "/System/Library/ColorSync/Profiles/sRGB Profile.icc"`) into every RGB PNG/JPEG.
- **Interactive PDF links:** Place named destinations with `anchor.create {"name": "..."}` and link citations/figures via `hyperlink.create {"anchor": "..."}` (or `url` / `email`).
- **Academic journal publishing:** For Word (`.docx`) manuscripts and journal brand profiles, pair this with [academic-typesetter](https://github.com/hasanur-rahman079/academic-typesetter).
