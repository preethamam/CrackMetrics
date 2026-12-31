# Code structure

```
crackwidth.m                  Main program: crack width and length
crackBranchesExtraction.m     Branch removal and region classification
compileMexFiles.m             Compiles the C and C++ files
setupPaths.m                  Adds src/ and thirdParty/ to the MATLAB path
src/                          Project code
thirdParty/                   Code by other authors
tests/                        Automated tests
archive/                      Older versions, not on the MATLAB path
data/samples/                 Sample image, crop_A.bmp
results/figures/              Saved MATLAB figures
docs/                         Documentation
```

`experiments/`, most of `results/` and the rest of `data/` exist only on the author's computer. Git ignores `experiments/`, and ignores image, `.mat`, `.txt` and `.pdf` files except the sample image and the images in `docs/images/`.

## `src/`

| Folder | File | Purpose |
|---|---|---|
| `preprocessing/` | `imconversion2gray` | Reads an image and converts it to grayscale |
| | `filterStageI` | Bridges small gaps and removes stray pixels |
| `crackDetection/` | `crackDetectSalembierSinhaJahan` | Morphological crack detection |
| | `mfat`, `probabiliticMFATSigmas` | Detection with a fractional anisotropy tensor |
| `classification/` | `classifierOutput` | Runs the ANN, KNN and SVM classifiers on an image |
| | `realCracksClassifierOutputPaper` | Variant used by `mfat` |
| | `crackNonCrackFeaturesLabels2018Revised5JahanFeatures` | Computes the five shape features |
| | `fixClass2Labels` | Removes regions classed as non-crack |
| `deepLearning/` | `crackDenseLinkNet` | Calls the Python network from MATLAB |
| | `tail_test_OldBestModel_MATLAB.py` | Runs the network on one image (used by default) |
| | `tail_test_MATLAB.py` | Variant for a model with encoder depth 4 |
| | `torch_utils.py` | Losses, dataset and helpers |
| | `train_summary_table.py` | Prints a summary of the network |
| `skeleton/` | `skeletonOrientation` | Local direction of the centerline |
| | `skeletonBranches` | Splits the centerline into branches with ordered pixels |
| `branchAnalysis/` | `crackDeBrancherBP2EPnBPLengthConstraintFeb2019` | Branch removal used by `crackBranchesExtraction.m` |
| | `crackDeBrancherBP2EPnBPLengthConstraint` | Earlier version |
| | `bpDetectionMohsin`, `bpDetectionV7Matlab` | Trace strands between branch points and end points |
| | `Points`, `Strand` | Data classes for the tracing |
| `widthMeasurement/` | `crackAnalysis` | Measures the widths and computes the statistics |
| | `crackWidthLocation` | Steps from the centerline to the crack edge. Without its last argument, it works as in earlier versions |
| | `crackThickness` | Finds the largest circle that fits in the crack at given points |
| | `crackWidthMap`, `crackWidthMapVisualize` | Compute and draw the smooth width map |
| | `writeOutput` | Script that writes the statistics file |
| `syntheticCracks/` | `energyGrey`, `energyRGB`, `findOptSeam` (and `2`, `3`) | Seam-based generation of artificial cracks |
| | `makeThickLines` | Draws lines of known thickness for testing |
| `utils/` | `normalize` | Scales values to 0–1. It hides MATLAB's own `normalize` |
| | `bwLabel2RGB` | Colors connected regions |

## `tests/`

| File | Purpose |
|---|---|
| `testMeasurement` | Measures shapes with a known answer |
| `testMainProgram` | Runs a temporary copy of `crackwidth.m` on small images and the sample image |

## `thirdParty/`

| Folder | Contents |
|---|---|
| `frangiFilter/` | Frangi filter and its Hessian functions |
| `anisotropicDiffusion/` | `anisodiff2D` |
| `fastMarching/` | Fast marching, shortest path and `skeletonFMM`. Keep `functions/` and `shortestpath/` beside `msfm.m`, which looks for them there |
| `skeleton/` | The `'alex'` skeleton: `skeleton.cpp`, its license and the compiled files |
| `voronoiSkeleton/` | `voronoiSkel` and `qhull.exe` |
| `lineDrawing/` | Bresenham variants, `dda` and `getmidpointcircle` |
| `misc/` | `arclength`, `geodesicDist`, `imoverlay` and `WaitbarParfor` |

## `archive/`

Earlier branch removal and branch point code, in MATLAB and Python. Some files share names with those in `src/`, so do not add this folder to the MATLAB path.
