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

Three things to check:

- **Widths from photos:** `1` can make a crack look much wider than it is, so compare the detected crack with the photo before using the widths. See [Limitations](methodology.md#limitations).
- **Color photos with `1` or `2`:** comment out the line `Igray = Ioriginal;`. It replaces the grayscale image with the original one.
- **Large images:** set `resizeScale` below 1, such as `0.25`, to save time. The results are corrected for the resizing, so do not change `pixelScale`. Earlier versions always reduced color images to 25% with `3`, without this correction.

### Main settings

| Setting | Meaning | Current value |
|---|---|---|
| `pixelScale` | Real-world size of one pixel of the original image, such as mm per pixel | `1` (results in pixels) |
| `resizeScale` | Resize factor of the input image. `1` is full size and most accurate | `1` |
| `thinPrune` | Centerline method: `'conventional'`, `'alex'`, `'voronoi'` or `'FMM'` | `'alex'` |
| `pruneThresh` | Branch pruning for `'alex'`, as a fraction of the longer image side | `0.1` |
| `skelOrientBlockSize` | Window for estimating the centerline direction (odd, at least 3) | `5` |
| `movWindowSize` | Moving window for smoothing the widths along each branch | `3` |
| `movWindowType` | `'mean'` or `'median'` smoothing | `'mean'` |
| `trueDistanceWidth` | `true` gives the true distance across diagonal cracks; `false` counts pixels | `false` |
| `maxWidthRatio` | Drops width lines longer than this many times the local thickness (junction outliers). `Inf` keeps all | `1.3` |
| `morphClose` | `1` closes small gaps before thinning | `0` |
| `BWWF_crackWidthLine_background` | Color of crack pixels that no width line covers: `'white'` or `'black'` | `'white'` |
| `crackMapBackground` | Background of the smooth width map: `'white'` or `'black'` | `'black'` |
| `crackMapSmoothness` | Smoothing length of the width map in pixels; larger is smoother | `5` |
| `crackLineMovie` | `1` draws the width lines one at a time | `0` |
| `nmin`, `nmax` | Crack size range in pixels, for `imageAlgotithmSwitch = 2` | `2`, `40` |

Not every `thinPrune` method works on every platform; see [Installation](installation.md#centerline-methods-by-platform).

### Output

The statistics are saved to `results/statistics/ZZZ_crackStatistics.txt`, replacing the previous run:

```
Crack thickness         Value
---------------------------------
maximum:              21.5000
minimum:              3.0000
average:              12.1667
standard deviation:   2.7117
RMS:                  12.4648
---------------------------------
Crack length          882.0000
```

The program also opens figures showing:

- The width histogram, density and cumulative distribution
- The centerline, distance map and perpendicular directions
- The crack colored by width, and the width along the centerline
- The tangent and normal angles
- One example width line
- The smooth width map over the whole crack area

The width of every centerline pixel is in the workspace variable `crackWidthscaled`. It is `NaN` where there is no width: at junction outliers, and at gaps in the crack. The smooth map is in `widthMap`.

## Running the tests

From the project folder:

```matlab
runtests('tests')
```

The tests measure shapes with known widths, and run the whole program on small images and the sample image. They do not change `crackwidth.m` or the saved results, and take a few minutes.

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
