# Usage

## Measuring crack width

Edit the settings at the top of `crackwidth.m`, then run it from the project folder.

### Choosing the input

Set `ImageID` to your image, then choose how it is processed with `imageAlgotithmSwitch` (spelled this way in the code):

| Value | Use it for | Processing |
|---|---|---|
| `0` | Dark crack on a white background | Threshold. Color images are inverted; single-channel images are **not** |
| `1` | Photo | Anisotropic diffusion, then Frangi filter |
| `2` | Photo | Morphological filters at several angles |
| `3` | White crack on a black background | Threshold. This is the current setting |

Two things to check:

- **Color photos with `1` or `2`:** comment out the line `Igray = Ioriginal;`. It replaces the grayscale image with the original one.
- **Color images with `3`:** the image is reduced to 25% of its size first, so widths are in reduced pixels. Allow for this in `pixelScale`, or save the mask as a single-channel image.

### Main settings

| Setting | Meaning | Current value |
|---|---|---|
| `pixelScale` | Real-world size of one pixel, such as mm per pixel | `1` (results in pixels) |
| `thinPrune` | Centerline method: `'conventional'`, `'alex'`, `'voronoi'` or `'FMM'` | `'alex'` |
| `pruneThresh` | Branch pruning for `'alex'`, as a fraction of the longer image side | `0.1` |
| `skelOrientBlockSize` | Window for estimating the centerline direction (odd, at least 3) | `5` |
| `movWindowSize` | Moving-average window for the widths | `3` |
| `morphClose` | `1` closes small gaps before thinning | `0` |
| `BWWF_crackWidthLine_background` | Color of crack pixels that no width line covers: `'white'` or `'black'` | `'white'` |
| `crackLineMovie` | `1` draws the width lines one at a time | `0` |
| `nmin`, `nmax` | Crack size range in pixels, for `imageAlgotithmSwitch = 2` | `2`, `40` |

Not every `thinPrune` method works on every platform; see [Installation](installation.md#centerline-methods-by-platform).

### Output

The statistics are saved to `results/statistics/ZZZ_crackStatistics.txt`, replacing the previous run:

```
Crack thickness         Value
---------------------------------
maximum:              79.6667
minimum:              4.3333
average:              15.9941
standard deviation:   7.4776
RMS:                  17.6544
---------------------------------
Crack length          1238.0000
```

The program also opens figures showing:

- The width histogram, density and cumulative distribution
- The centerline, distance map and perpendicular directions
- The crack colored by width, and the width along the centerline
- The tangent and normal angles
- One example width line

The width of every centerline pixel is in the workspace variable `crackWidthscaled`.

## Removing branches

`crackBranchesExtraction.m` detects the crack, removes short side branches and rejects non-crack regions with trained classifiers. Before running it, set:

- `ImageID`: your image
- `Classifier_folder`: the folder with the trained ANN, KNN and SVM `.mat` files, which are not included in this repository

It also loads `data/tform.mat`, which is not included either. Only the commented-out image alignment code uses it, so you can comment out that `load` line.

## Problems and solutions

| Message | Solution |
|---|---|
| `Undefined function 'setupPaths'` | Open the project folder in MATLAB first |
| `Undefined function 'skeleton'` | [Compile the C and C++ files](installation.md#compiling-the-c-and-c-files), or use `thinPrune = 'conventional'` |
| `Execution of script rk4 as a function is not supported` | [Compile the C and C++ files](installation.md#compiling-the-c-and-c-files) |
| `qhull returned an error` | Install Qhull, and make sure MATLAB can find it |
