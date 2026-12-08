# Bolus — header and search artwork

## Clinical clarity

The existing campaign communicates through scale and restraint: monumental type, open space, and tangible records. The new artwork carries that vocabulary into wide compositions. Meticulously aligned typography supplies the structure; product imagery supplies the evidence.

Black, white, and the existing blue outline remain the foundation. Small colors belong to the real app and its output. The dark treatment makes the move away from paper feel decisive. The light treatment gives the finished record the clarity of a carefully prepared clinical document.

Images retain their original content and proportions. The crumpled record, device frames, app screens, and exported pages come from the existing campaign assets. Each composition is crafted with short headlines, controlled overlap, and a deliberate separation between foreground and supporting material.

The center must remain complete when the surroundings disappear. Painstaking placement keeps each headline and principal product image inside Apple's published art safe area. Supporting paper imagery may sit outside that boundary. The full canvas and the protected center are reviewed separately.

## Deliverables

- Direction 1: Ditch Paper — dark header, light search creative.
- Direction 3: Clean. Legible. Defensible. — light header and search creative, emphasizing the exported record.
- Four opaque RGB PNG exports: header 3840 × 1646; search 3840 × 2560.
- Four PDF masters containing native text, vector outlines, and placed original imagery.
- Two presentation boards and a protected-center proof sheet. Proofs are for review, not upload.

## Typography

SF Pro Display Bold and Regular, explicitly loaded from the installed OTF files. The existing slide exports have no recoverable font metadata; this follows the accompanying Bolus brand guide and visually matches their bold, tightly spaced treatment.

## Source imagery

All paths below are relative to the Bolus Website workspace.

- `Assets/Crumpled Sample Record.png`
- `Screenshots for Website/Hero Page/Ipad Landscape Timeline Hero Page Dark Mode.png`
- `App Store Previews/iPhone/iphone light mode.png`
- `App Store Previews/Sample Record PNG/Page 1 .png`
- `App Store Previews/Sample Record PNG/Page 2.png`
- `App Store Previews/Sample Record PNG/Page 3.png`

## Production and validation

`sources/render.swift` reproduces all exports using AppKit and Core Graphics. It preserves source images without generative changes. The PDF masters can be imported into a vector design tool; app UI and record pages remain embedded raster images at their source resolution.

Art safe areas: header x1097, y493, width1646, height661; search x836, y765, width2168, height1030. Automated geometry checks cover the entire headline and primary device or record. The `protected-center-proof.png` shows these exact regions without implying a particular device's App Store layout.

Apple references: [best practices](https://developer.apple.com/app-store/asset-best-practices/) and [creative asset specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications).

These are review candidates. Live App Store Connect previews and upload validation have not been performed.
