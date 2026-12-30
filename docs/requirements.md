# Requirements

What CrackMetrics must do, what it needs to run, and how to check it. This describes the current software; [known gaps](#known-gaps) are listed separately.

## Purpose

Measure the width and length of cracks in images of concrete, pavement and similar surfaces, for engineers and researchers who use MATLAB.

## Software and hardware

| Need | Used for | Required |
|---|---|---|
| MATLAB (tested with R2025b) | Everything | Yes |
| Image Processing Toolbox | Everything | Yes |
| Statistics and Machine Learning Toolbox | Statistics, KNN and SVM | Yes |
| Deep Learning Toolbox | ANN in `crackBranchesExtraction.m` | Optional |
| Parallel Computing Toolbox | GPU option of `imconversion2gray` | Optional |
| C and C++ compiler | `compileMexFiles` | Depends on the [platform and method](installation.md#centerline-methods-by-platform) |
| Qhull | `'voronoi'` on Linux and macOS | Optional |
| Python, PyTorch and an NVIDIA GPU | CrackDenseLinkNet | Optional |

The Python packages are listed in [Installation](installation.md#python-for-crackdenselinknet).

## Input

| ID | Requirement |
|---|---|
| I1 | Accept single-channel and three-channel images that MATLAB's `imread` can read |
| I2 | Accept photos, and black-and-white crack masks with either polarity |
| I3 | Let the user set the real size of one pixel; the default of 1 gives results in pixels |

## Functions

| ID | Requirement |
|---|---|
| F1 | Detect cracks in photos with a Frangi filter or morphological filters |
| F2 | Extract a one-pixel centerline with a choice of four methods |
| F3 | Measure the width perpendicular to the centerline at every centerline pixel |
| F4 | Measure the crack length from the centerline |
| F5 | Report maximum, minimum, average, standard deviation and RMS width |
| F6 | Save the statistics to `results/statistics/`, creating the folder if needed |
| F7 | Show the centerline, perpendicular directions, width map and width distribution |
| F8 | Remove short side branches and reject non-crack regions with trained classifiers |
| F9 | Optionally segment cracks with a deep network |

## Quality

| ID | Requirement |
|---|---|
| Q1 | `crackwidth.m` runs from a fresh clone with the included sample, without editing, on Windows, Linux and Intel macOS |
| Q2 | Paths do not depend on the current folder and may contain spaces |
| Q3 | Repeated runs on the same image give the same statistics |
| Q4 | Private data, trained models and personal experiments stay out of the repository |
| Q5 | Third-party code stays in `thirdParty/`, or is credited in the README, with its authors' names |

## Acceptance checks

With `data/samples/crop_A.bmp` and otherwise unchanged settings:

| `thinPrune` | `pruneThresh` | Average | Maximum | Length |
|---|---|---|---|---|
| `'alex'` | `0.1` | 15.3583 | 44.0000 | 882 |
| `'alex'` | `0.5` | 15.8637 | 44.0000 | 559 |
| `'conventional'` | Not used | 15.9941 | 79.6667 | 1238 |

These were measured with MATLAB R2025b on an Intel Mac.

## Known gaps

- Windows and Linux have not been tested since the project was reorganized.
- The trained classifiers and the deep network model are not included, so F8 and F9 cannot be run from the repository alone.
- Width and length are pixel counts and have known biases. See [Limitations](methodology.md#limitations).
- There are no automated tests.
