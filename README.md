# CrackMetrics

MATLAB code that measures the width and length of cracks in images of concrete, pavement and similar surfaces. It finds the crack, extracts its centerline, and measures the width perpendicular to the centerline at every centerline pixel.

| Crack | Distance map |
| --- | --- |
| ![Crack mask](docs/images/crackMask.png) | ![Distance map with the centerline in gray](docs/images/crackDistanceMap.png) |
| **Crack width** | **Crack closeup** |
| ![Width lines across the crack](docs/images/crackWidthVariation.png) | ![Closeup of the width lines at a junction](docs/images/crackWidthVariationCloseup.png) |
| **Smooth crack width map** | **Smooth crack width map closeup** |
| ![Smooth crack width map](docs/images/crackWidthMap.png) | ![Closeup of the smooth width map at a junction](docs/images/crackWidthMapCloseup.png) |

*Example output, with widths in pixels. In the crack width images, each line across the crack is colored by the local width, and white areas have no width line. The closeups have their own color scale. Made from `docs/images/crackMask.png` with `thinPrune = 'conventional'`.*

## Features

- Width at every centerline pixel, with maximum, minimum, average, standard deviation and RMS
- Crack length from the centerline
- Smooth width map that covers the whole crack area
- Junction outliers removed, so side branches do not inflate the widths
- Optional true-distance widths for diagonal cracks
- Optional resizing of large images, with the results still in the original scale
- Input can be a photo or an already segmented black-and-white crack image
- Crack detection with anisotropic diffusion and a Frangi filter, or with morphological filters
- Four centerline methods: thinning, pruned skeleton, Voronoi and fast marching
- Side-branch removal, with ANN, KNN and SVM classifiers to reject non-crack regions
- Optional segmentation with a deep network (CrackDenseLinkNet)

## Accuracy on synthetic cracks

Measured values compared with the known values of synthetic cracks. These plots were made with an earlier version of the width measurement, which read about two pixels high:

| Width (r = 0.994)                                                            | Length (r = 0.973)                                                             |
| ------------------------------------------------------------------------------ | -------------------------------------------------------------------------------- |
| ![Measured and true width](docs/images/correlationCrackWidthSynthetic.png) | ![Measured and true length](docs/images/correlationCrackLengthSynthetic.png) |

## Requirements

- MATLAB with the Image Processing Toolbox and the Statistics and Machine Learning Toolbox
- Deep Learning Toolbox, only for the classifiers in `crackBranchesExtraction.m`
- Python with PyTorch and an NVIDIA GPU, only for CrackDenseLinkNet

See [Requirements](docs/requirements.md) for the full list, and [Installation](docs/installation.md) for details, including which centerline methods work on Windows, Linux and macOS.

## Quick start

1. Clone the repository and open its folder in MATLAB.
2. On an Apple silicon Mac, run `compileMexFiles` once. Compiled files for Windows, Linux and Intel Macs are included; see [Installation](docs/installation.md#compiling-the-c-and-c-files).
3. Run it:

   ```matlab
   crackwidth
   ```

This measures the sample image `data/samples/crop_A.bmp`. For your own crack, change `ImageID` in `crackwidth.m`. The figures open in MATLAB, and the statistics are saved to `results/statistics/ZZZ_crackStatistics.txt`. For photos and other settings, see [Usage](docs/usage.md).

## How it works

1. **Detect** the crack and convert the image to black and white.
2. **Thin** the crack to a one-pixel centerline.
3. **Estimate** the local direction of the centerline, and from it the perpendicular.
4. **Trace** the perpendicular both ways to the crack edges, and count the pixels between them.
5. **Clean** the widths: drop junction outliers, and smooth along each branch.
6. **Report** the widths and length, multiplied by the pixel scale.

[Methodology](docs/methodology.md) covers each step and its limitations.

## Project structure

```
├── README.md
├── LICENSE
├── crackwidth.m                  Main program: crack width and length
├── crackBranchesExtraction.m     Branch removal program
├── compileMexFiles.m             Compiles the C and C++ files
├── setupPaths.m                  Adds src/ and thirdParty/ to the MATLAB path
├── src/
│   ├── preprocessing/            imconversion2gray, filterStageI
│   ├── crackDetection/           crackDetectSalembierSinhaJahan, mfat,
│   │                             probabiliticMFATSigmas
│   ├── classification/           classifierOutput, realCracksClassifierOutputPaper,
│   │                             crackNonCrackFeaturesLabels2018Revised5JahanFeatures,
│   │                             fixClass2Labels
│   ├── deepLearning/             crackDenseLinkNet and its Python scripts
│   ├── skeleton/                 skeletonOrientation, skeletonBranches
│   ├── branchAnalysis/           crackDeBrancherBP2EPnBPLengthConstraint (and Feb2019),
│   │                             bpDetectionMohsin, bpDetectionV7Matlab, Points, Strand
│   ├── widthMeasurement/         crackAnalysis, crackWidthLocation, crackThickness,
│   │                             crackWidthMap, crackWidthMapVisualize, writeOutput
│   ├── syntheticCracks/          energyGrey, energyRGB, findOptSeam (and 2, 3),
│   │                             makeThickLines
│   └── utils/                    normalize, bwLabel2RGB
├── thirdParty/
│   ├── frangiFilter/             frangiFilter2D, hessian2D, eig2image
│   ├── anisotropicDiffusion/     anisodiff2D
│   ├── fastMarching/             skeletonFMM, msfm, shortestpath
│   ├── skeleton/                 skeleton (source and compiled files)
│   ├── voronoiSkeleton/          voronoiSkel, qhull.exe
│   ├── lineDrawing/              bresenham (and 2, 3, 4), dda, getmidpointcircle
│   └── misc/                     arclength, geodesicDist, imoverlay, WaitbarParfor
├── tests/                        Automated tests
├── archive/                      Older MATLAB and Python versions
├── data/
│   └── samples/                  Sample image, crop_A.bmp
├── results/
│   └── figures/                  Saved MATLAB figures
└── docs/
    ├── installation.md           Toolboxes, compiling C files, Python setup
    ├── usage.md                  Settings, inputs and outputs
    ├── methodology.md            How the measurement works, and its limitations
    ├── codeStructure.md          What each file does
    ├── requirements.md           What the software must do, and how to check it
    └── images/                   Figures used in the documentation
```

`crackwidth.m` creates `results/statistics/` when it runs. Trained models and personal experiment scripts are not included in the repository.

[Code structure](docs/codeStructure.md) describes each file.

## Third-party code

The files in `thirdParty/` belong to their authors and keep their own terms. They include:

- Frangi filter, by Marc Schrijver and D. Kroon
- Fast marching, shortest path and skeleton, by D. Kroon
- `'alex'` skeleton, by [Nicholas Howe](https://www.mathworks.com/matlabcentral/fileexchange/11123-better-skeletonization), after a method by Alex Telea (BSD license)
- `anisodiff2D`, by Daniel Simoes Lopes, based on `anisodiff` by Peter Kovesi
- Voronoi skeleton, by Yohai Bar Sinai, which uses [Qhull](http://www.qhull.org)
- `arclength`, by John D'Errico
- `getmidpointcircle`, by Jean-Yves Tinevez
- `WaitbarParfor`, by Yun Pu
- `build.m` for the `'alex'` skeleton, by B. Schauerte
- `imoverlay`, by The MathWorks

The other files, such as `geodesicDist`, `dda` and the `bresenham` variants, do not name an author. Only the `'alex'` skeleton comes with a license file here, so check the terms of the other code before you redistribute it.

In `src/`, `probabiliticMFATSigmas` is by Haifa F. Alhasson, based on code by T. Jerman, and `skeletonOrientation` is by The MathWorks.

## License

The project's own code is released under the [MIT License](LICENSE).

## Author

Dr. Preetham Manjunatha, University of Southern California
