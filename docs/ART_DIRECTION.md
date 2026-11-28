# Art direction
Target: readable retro anime VN portraits, limited cel-shading, restrained detail, crisp contours, pixel-art world maps. Avoid glossy gradients, ornamental concept sheets and embedded UI/text in runtime sprites. Cozy amber interiors against blue-grey exteriors.
## Asset contract (proposed)
- For the opening lobby, use the scene-specific sizes, foot anchors and animation cadence in [First playable scene](LOBBY.md).
- Portrait masters: RGBA PNG 1024x1792, fixed canvas; preserve actual original resolution in art_source. Anchor bottom center; document face landmarks and crop separately per pose.
- Facial overlays: identical canvas and alignment, only permitted facial region changes. Compare pixels outside mask; inspect at game scale. Maintain character identity, outfit and lighting.
- World sprites: tentative 32x48 frame, 4 directions x 3 frames, consistent foot anchor, no labels/background. Separate atlas and JSON metadata.
- Backgrounds: no characters, no text, separate map layers where applicable.
- Manifest: id, version, source, rights/provenance, dimensions, pivot, frames (if applicable), QA status. Record rejected samples separately. Don't publish uncleared references.
## Acceptance
Verify alpha, edge noise, clipping, alignment, readability, anatomy and visual consistency. Deliver actual PNGs and JSON, not a presentation sheet. Godot import check is required before runtime acceptance.
