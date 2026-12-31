# Installation

## MATLAB

| Program | Toolboxes |
|---|---|
| `crackwidth.m` | Image Processing; Statistics and Machine Learning |
| `crackBranchesExtraction.m` | The two above, plus Deep Learning |

The Parallel Computing Toolbox is needed only if you turn on the GPU option of `imconversion2gray`.

There is nothing to install for the project itself. Both programs call `setupPaths`, which adds `src/` and `thirdParty/` to the MATLAB path for the session. To call the functions yourself, run `setupPaths` once from the project folder.

## Centerline methods by platform

The method is set with `thinPrune` in `crackwidth.m`. Some methods need compiled files.

| `thinPrune` | Windows | Linux | macOS |
|---|---|---|---|
| `'conventional'` | Yes | Yes | Yes |
| `'alex'` | Yes | Yes | Intel: yes. Apple silicon: compile first |
| `'voronoi'` | Yes, `qhull.exe` is included | Install Qhull | Install Qhull |
| `'FMM'` | Yes, compiled files are included | Compile first | Compile first |

**`'voronoi'` on Linux and macOS:** the `qhull` command must be on the path that MATLAB uses. Check with `system('qhull')`.

## Compiling the C and C++ files

Compile only if the table above says so. You need a compiler that MATLAB supports, such as Xcode on macOS, GCC on Linux or MinGW-w64 on Windows. `mex -setup C` and `mex -setup C++` show the current ones.

From the project folder, run:

```matlab
compileMexFiles
```

This builds the `'alex'` skeleton (`skeleton.cpp`) and the fast marching files (`msfm2d.c`, `msfm3d.c` and `rk4.c`) next to their source files. It was tested with MATLAB R2025b on an Intel Mac, where `'FMM'` then runs on the sample image. It has not been tested on Windows, Linux or Apple silicon.

To build only the `'alex'` skeleton, run this from `thirdParty/skeleton/`:

```matlab
mex LINKEXPORTCPP= skeleton.cpp   % macOS
mex skeleton.cpp                  % Windows and Linux
```

On macOS, `LINKEXPORTCPP=` avoids the linker error `Undefined symbols: _mexCreateMexFunction`, which recent versions of Xcode give for this file.

## Python, for CrackDenseLinkNet

This part is optional. `src/deepLearning/crackDenseLinkNet.m` runs a Python script that needs:

- An NVIDIA GPU with CUDA
- Anaconda in `~/anaconda3`, with an environment named `minkowski`
- A trained model file, which is not included in this repository
- These packages:

```bash
pip install torch torchvision segmentation-models-pytorch torchsummaryX \
    opencv-python albumentations scikit-image matplotlib natsort \
    hdf5storage tqdm setproctitle
```

The scripts use `smp.utils.metrics` from `segmentation-models-pytorch`. If that is missing in your version, install an older release.

To use another environment name or Anaconda folder, edit the command in `crackDenseLinkNet.m`. It uses the shell's `source` command, so it does not run on Windows as written.
