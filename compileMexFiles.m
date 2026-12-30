function compileMexFiles()
%COMPILEMEXFILES Compile the C and C++ files used by the project.
%   compileMexFiles builds the 'alex' skeleton and the fast marching files
%   for the current platform. It needs a compiler that MATLAB supports;
%   run "mex -setup C" and "mex -setup C++" to check.
%
%   Compiled 'alex' files for Windows, Linux and Intel macOS are included,
%   so this is only needed for other platforms or the 'FMM' method.

projectRoot  = setupPaths();
skeletonDir  = fullfile(projectRoot, 'thirdParty', 'skeleton');
marchingDir  = fullfile(projectRoot, 'thirdParty', 'fastMarching');
functionsDir = fullfile(marchingDir, 'functions');
pathDir      = fullfile(marchingDir, 'shortestpath');

% 'alex' skeleton
if ismac
    % Recent Xcode linkers reject MATLAB's default C++ export list
    mex('LINKEXPORTCPP=', '-outdir', skeletonDir, fullfile(skeletonDir, 'skeleton.cpp'));
else
    mex('-outdir', skeletonDir, fullfile(skeletonDir, 'skeleton.cpp'));
end

% Fast marching: this code expects 32-bit array dimensions
mex('-compatibleArrayDims', '-outdir', functionsDir, fullfile(functionsDir, 'msfm2d.c'));
mex('-compatibleArrayDims', '-outdir', functionsDir, fullfile(functionsDir, 'msfm3d.c'));
if ispc
    mex('-compatibleArrayDims', '-outdir', pathDir, fullfile(pathDir, 'rk4.c'));
else
    % Older C rules for inline functions, otherwise rk4.c fails to link
    mex('-compatibleArrayDims', 'CFLAGS=$CFLAGS -std=gnu89', '-outdir', pathDir, fullfile(pathDir, 'rk4.c'));
end
rehash
end
