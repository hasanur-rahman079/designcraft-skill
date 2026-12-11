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
- **UTF-8 byte offsets & exact anchor/link ordering:** `text.select` uses UTF-8 byte offsets (`len(s.encode("utf-8"))`), and `anchor.create` inserts a marker that shifts all subsequent byte offsets in that story. Always run in this exact order:
  1. Apply all `style.paragraph.apply` / `style.character.apply` passes.
  2. Wire external `hyperlink.create {"url": ...}` / `{"email": ...}` on untouched offsets.
  3. Insert destination `anchor.create {"name": ...}` in **reverse order** (highest byte offset down).
  4. Wire internal `hyperlink.create {"anchor": ...}` in earlier prose spans (anchors now exist, and prose offsets before the anchor section are untouched).
- **Exact text-frame height fitting (never guess multi-line heights):** Avoid rough `len / chars_per_line` height estimates for captions or callout cards. Snap the frame with `object.fit {"ids": [id], "mode": "fitFrameToContent", "axis": "height", "ref": 0}` and read its exact rendered `bounds` (`[x0, y0, x1, y1]`) via `document.inspect` to position divider rules and subsequent frames with zero wasted whitespace.
- **Native Booktabs tables (`table.convertFromText`):** Capture the created table ID from the conversion step (`"$<idx>.table"` — never hardcode `0`). Apply paragraph styles via `style.cell.create` + `style.cell.apply`, clear outer/vertical strokes via `table.options` (`border: {weight: 0, color: "[None]"}`, `altRows`) and `table.setCell` (`edges: ["left","right","innerVertical"]`, weight `0`), and apply subtle `innerHorizontal` hairlines plus distinct header/bottom rules.
- **Auto page numbers & custom starting numbers:** Insert `\ue000` (Private Use Area U+E000) in a parent text frame; set a custom starting page number with `layout.section {"page": 1, "startNumber": 255}`.
- **CLI rendering flags:** Export PNG previews via `designcraft-cli run --in doc.designcraft --scale 1.5 --all-pages ./preview` or single pages with **0-based** `--page N --export page.png` (there is no `render` subcommand).
- **Widow/orphan protection:** Use `keepWithNext: 2`, `keepLinesTogether: true`, `keepFirst: 2`, `keepLast: 2`, and `keepAllLines: true` (for references/entries that must not split across pages).
- **Inline anchored icons (e.g. ORCID badges):** Glue with narrow no-break space `\u202f` and insert via `anchored.insert` (`position: "inline"`) from **right-to-left** (highest byte offset down) so earlier offsets never shift.
- **Strict PDF/X-4 assets (SVGs & off-white JPEGs):** Define all swatches in CMYK (`{c, m, y, k}`). Never place raw `.svg` files into PDF/X-4 documents (they emit unprofiled RGB vector fills) — rasterize SVGs at `3×–5×` via `designcraft-cli run --scale 4.0 --export badge.png` and embed the macOS sRGB ICC profile (`sips -m "/System/Library/ColorSync/Profiles/sRGB Profile.icc"`). For JPEG logos on white paper, whiten near-white neutral pixels (`r,g,b >= 238`, channel delta `<= 10` → `#FFFFFF`) before ICC-tagging so zero faint box edges print.
- **Academic journal publishing:** For Word (`.docx`) manuscripts and journal brand profiles, pair this with [academic-typesetter](https://github.com/hasanur-rahman079/academic-typesetter).
