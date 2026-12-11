# Nythera V3 world pass

V3 replaces the previous 2048-square medieval generator with a complete 4096-square reserved world footprint. It is intended to address the reported incomplete map, buried roads, cone-like trees and incoherent medieval buildings.

## Design targets
- Broad continuous terrain, with a river valley as a strong geographic landmark.
- Roads made from short segments whose heights are sampled along the route.
- Rounded multi-part tree crowns rather than primitive cone silhouettes.
- A legible village center and a castle with connected defensive walls and a central keep.
- More natural color variation: grass, pale stone, terracotta roofs, timber and teal water.

## Generated landmarks
- Arrival point near the center.
- Briarwatch village to the east.
- Highcourt castle to the west.
- River and stone bridge through the central valley.
- Forest belts, upland boulders and meadow flowers.

## Safety
The script deletes only known generated Nyverse folders and terrain inside the 4096 x 4096 reserved footprint. It intentionally does not delete UI, character creator, scripts, remotes or player data. A place backup is still mandatory because terrain inside that footprint is replaced.

## Validation status
The script was committed to the feature branch but has **not** been run inside Roblox Studio. This is a stronger procedural foundation, not a claim that every mesh-like shape or slope is already production-ready. The next pass should be driven by an actual Studio render.
