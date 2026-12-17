# Editable card artwork

Both modes use these duplicate templates, with the name and personal number drawn by `NationCard.swift`. `Is host` defaults to on and selects `Shared.hostName` and `Shared.hostPersonNbr`. Turn it off to display the profile values saved in settings. Both modes use the same font, automatic alignment, and manual padding:

- `stuk/Assets.xcassets/malmocard_editable.imageset/card.png`
- `stuk/Assets.xcassets/nationcard_editable.imageset/card.png`
- `stuk/Assets.xcassets/studentlundcard_editable.imageset/card.png`

The originals were preserved. The built-in imagegen tool created each template from its corresponding original, using this prompt:

> Use case: precise-object-edit. Edit target: the attached existing card artwork for an iOS app. Create a duplicate template. Remove ONLY the printed personal name 'Axel Langenskiöld' and the printed personal identity number '020117-3713', filling those two text locations with the exact surrounding background (white or gray gradient). Leave that area blank so the app can draw editable text there. Preserve the exact image orientation, original aspect ratio, framing, resolution, card edges, all remaining text, dates, logos, photographs, numbers and artwork. Do not redesign, rotate, crop, add any text, or modify any other detail. Match the background seamlessly.

Card text uses the bundled Poppins Medium font at 14 points for both lines on all three cards. The Malmö font, weight, size, and row positions were compared directly with the supplied original screenshot (`IMG_0654.JPEG`, name “Annabelle Dersén”). Font sizes remain fixed relative to the card artwork. The font and its SIL Open Font License are in `stuk/Fonts/`.

Automatic text alignment defaults to on. Both lines share the printed text's leading edge, 36 points from the top of the rotated card, regardless of name length or old padding values. Turn automatic alignment off to use manual padding: the first padding positions the Malmö text, and the second positions the nation and Studentlund text. Settings save immediately and persist across launches. Code defaults are in `Shared.swift`; saved settings take precedence. Code can also assign `Shared.shared.name` and `Shared.shared.personNbr` directly to update and save them.
