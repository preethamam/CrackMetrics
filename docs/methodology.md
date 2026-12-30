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

For each centerline pixel, the code takes the connected centerline pixels in a small window (5 × 5 by default) and finds the orientation of that segment. Adding 90° and 270° gives the two perpendicular directions.

## 4. Width

From each centerline pixel, the code steps along both perpendiculars until it reaches the background or the image border. Bresenham's algorithm draws a line between the two end points. The width is the number of pixels on that line, multiplied by `pixelScale`.

## 5. Statistics

The widths are smoothed with a moving average before the statistics are computed. The crack length is the number of centerline pixels, multiplied by `pixelScale`.

## Branch removal

`crackBranchesExtraction.m` finds the centerline's branch points and end points, and removes branches shorter than a set length. It then classifies each region as crack or non-crack using five shape features:

1. Eccentricity
2. Region area divided by the area term π × major axis × minor axis
3. Solidity
4. Absolute correlation between the pixel rows and columns
5. Compactness, the square root of area divided by perimeter

A circularity check can remove further regions.

## Limitations

- **End pixels are counted.** The width line normally ends on the first background pixel on each side, so widths tend to read about two pixels high. This matters most for thin cracks.
- **Diagonal distances are short.** Width and length are pixel counts, not straight-line distances, so a 45° line reads about 30% short.
- **Smoothing order.** The moving average follows MATLAB's column-by-column pixel order, not the path of the crack. Neighboring values may come from different places on a branched or horizontal crack.
- **Junctions and ends.** The direction is unreliable where branches meet and at crack ends, so widths there can be too large.
- **Camera angle.** One `pixelScale` is used for the whole image, so the camera should face the surface directly.
