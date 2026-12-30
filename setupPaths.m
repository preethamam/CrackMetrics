function projectRoot = setupPaths()
%SETUP_PATHS Add the project's source folders to the MATLAB path.
%   setupPaths adds src/ and thirdParty/ (with subfolders) to the path for
%   the current MATLAB session.
%
%   projectRoot = setupPaths also returns the absolute project folder.
%
%   archive/ and experiments/ are left out on purpose: archive/ contains
%   older files that share names with the ones in src/.

projectRoot = fileparts(mfilename('fullpath'));
addpath(projectRoot);
addpath(genpath(fullfile(projectRoot, 'src')));
addpath(genpath(fullfile(projectRoot, 'thirdParty')));
end
