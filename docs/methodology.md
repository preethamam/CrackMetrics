# Methodology

This page describes what `crackwidth.m` does, in order.

## 1. Crack detection

The result is a binary image with the crack in white. If the input is already a crack mask, it is only thresholded. For photos there are two methods.

**Diffusion and Frangi filter.** Anisotropic diffusion smooths surface texture while keeping edges. The Frangi filter then uses the eigenvalues of the Hessian matrix at several scales to pick out thin, line-like shapes. The result is smoothed again, thresholded with Otsu's method, and cleaned of isolated pixels.

**Morphological filter.** Opening and closing with line shapes of several lengths, at 0°, 45°, 90° and 135°, bring out dark, narrow features.

## 2. Centerline

The crack is reduced to a line one pixel wide.

| Method | Description |
|---|---|
| `conventional` | Repeated thinning. Simple, but keeps small side branches |
| `alex` | Skeleton with an importance value per pixel; low values are pruned |
| `voronoi` | Built from the Voronoi diagram of the crack boundary |
| `FMM` | Traces paths through a fast marching distance map |

## 3. Direction

For each centerline pixel, the code takes the connected centerline pixels in a small window (5 × 5 by default) and finds the orientation of that segment. Only pixels of the same branch are used, so a nearby branch does not turn the direction. Adding 90° and 270° gives the two perpendicular directions.

## 4. Width

From each centerline pixel, the code steps along both perpendiculars until it reaches the background or the image border. The two end points are the last pixels inside the crack. Bresenham's algorithm draws a line between them. The width is the number of pixels on that line, multiplied by `pixelScale`.

With `trueDistanceWidth = true`, the pixel count is divided by the larger of |cos θ| and |sin θ|, where θ is the angle of the perpendicular. This gives the distance across a diagonal crack; horizontal and vertical cracks do not change.

Widths are measured on the crack before morphological closing. Where the centerline crosses a gap that closing bridged, there is no width.

**Junction outliers.** Near a junction, a perpendicular can run into a side branch or along the crack. A line is dropped if it is longer than `maxWidthRatio` times the local thickness, which is twice the largest distance to the background found on the line, plus one pixel. Away from junctions, a line is kept if it is no longer than the largest circle that fits in the crack there; without this, valid lines next to blunt crack ends would be lost. Short runs of centerline pixels left beside a dropped line are dropped too.

**Resizing.** With `resizeScale` below 1, the image is shrunk first, and the pixel size becomes `pixelScale / resizeScale`. The results stay in the original scale, but are less precise: at `0.25`, one reduced pixel is four original pixels.

## 5. Statistics

The widths are smoothed with a moving mean or median along each branch separately, before the statistics are computed. Pixels without a width are left out of the statistics but still count toward the length. The crack length is the number of centerline pixels, multiplied by `pixelScale`.

## 6. Smooth width map

The measured widths are spread over every crack pixel by solving a smoothing equation on the crack pixels only, so values do not leak across the background from one branch to another. Parts far from any measured width, such as pruned side branches, use the diameter of the largest circle that fits there. The map is for display: it does not change the statistics, and smoothing lowers its peaks slightly.

## Branch removal

`crackBranchesExtraction.m` finds the centerline's branch points and end points, and removes branches shorter than a set length. It then classifies each region as crack or non-crack using five shape features:

1. Eccentricity
2. Region area divided by the area term π × major axis × minor axis
3. Solidity
4. Absolute correlation between the pixel rows and columns
5. Compactness, the square root of area divided by perimeter

A circularity check can remove further regions.

## Limitations

- **Diagonal distances are short by default.** Width is a pixel count, so a 45° crack reads about 30% narrow. Set `trueDistanceWidth = true` to correct this. Length is always a pixel count, so a 45° crack also reads about 30% short.
- **Junctions.** Width is not well defined where branches meet, so some junction pixels have no width.
- **Photos.** The Frangi filter (`imageAlgotithmSwitch = 1`) can widen the crack. On a dark-on-white copy of the sample image, with the `'conventional'` centerline, it gave an average width of 24.3 pixels at full size and 42.4 at `resizeScale = 0.25`; the original mask gives 11.6. The morphological filter (`2`) gave 11.6 at full size. That copy has no surface texture, so real photos will differ.
- **Resizing.** Shrinking the image can change a width by about one reduced pixel, and very thin cracks can disappear.
- **Camera angle.** One `pixelScale` is used for the whole image, so the camera should face the surface directly.
