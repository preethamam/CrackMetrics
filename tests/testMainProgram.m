function tests = testMainProgram
% TESTMAINPROGRAM Runs the whole of crackwidth.m on small images and the sample image.
%
% Each test runs a copy of crackwidth.m with changed settings in a temporary folder, so
% crackwidth.m and the saved results are not touched.

tests = functiontests(localfunctions);
end

function setupOnce(testCase)
testCase.TestData.path = path;
testCase.TestData.visible = get(groot, 'DefaultFigureVisible');
testCase.TestData.root = fileparts(fileparts(mfilename('fullpath')));
addpath(testCase.TestData.root);
setupPaths();
set(groot, 'DefaultFigureVisible', 'off');
end

function teardownOnce(testCase)
close all
set(groot, 'DefaultFigureVisible', testCase.TestData.visible);
path(testCase.TestData.path);
end

function setup(testCase)
testCase.TestData.folder = tempname;
mkdir(testCase.TestData.folder);
end

function teardown(testCase)
close all
rmdir(testCase.TestData.folder, 's');
end

%% Tests
function testSampleImage(testCase)
% The acceptance values in docs/requirements.md
expected = {'alex', 0.1, [12.1667 21.5000 882]
            'alex', 0.5, [12.3739 21.5000 559]
            'conventional', 0.1, [11.6061 21.3333 1238]};
for i = 1:size(expected, 1)
    result = runProgram(testCase, '', 'thinPrune', expected{i,1}, 'pruneThresh', expected{i,2});
    verifyEqual(testCase, [result.average result.maximum result.length], expected{i,3}, 'AbsTol', 1e-3);
end
end

function testShortCrack(testCase)
% Centerlines shorter than the tenth width line, which one figure shows
for n = [2 3 8]
    BW = false(40); BW(19:21, 15 + (1:n)) = true;
    result = runProgram(testCase, BW, 'thinPrune', 'conventional');
    verifyGreaterThan(testCase, result.length, 0);
end
end

function testResizeKeepsRealSize(testCase)
BW = bar(20);
for scales = [1 1 0.5; 1 0.25 0.5] % [pixelScale; resizeScale]
    result = runProgram(testCase, BW, 'thinPrune', 'conventional', ...
                        'pixelScale', scales(1), 'resizeScale', scales(2));
    tolerance = 0.5 * scales(1) / scales(2); % Half a resized pixel
    verifyEqual(testCase, result.average, 20 * scales(1), 'AbsTol', tolerance);
    verifyEqual(testCase, result.length, 380 * scales(1), 'RelTol', 0.1);
    verifyEqual(testCase, median(result.map(~isnan(result.map))), 20 * scales(1), 'AbsTol', tolerance);
end
end

function testColorMaskMatchesSingleChannel(testCase)
BW = bar(20);
single = runProgram(testCase, BW, 'thinPrune', 'conventional');
color = runProgram(testCase, repmat(uint8(BW) * 255, 1, 1, 3), 'thinPrune', 'conventional');
verifyEqual(testCase, color.widths, single.widths);
end

function testClosingDoesNotChangeWidths(testCase)
% Closing bridges the gap for the centerline, but the gap has no width
BW = bar(20); BW(:, 200:203) = false;
result = runProgram(testCase, BW, 'thinPrune', 'conventional', 'morphClose', 1);
verifyEqual(testCase, nnz(isnan(result.widths)), 4);
verifyEqual(testCase, result.average, 20, 'AbsTol', 1e-6);
end

%% Helpers
function BW = bar(width)
BW = false(120, 440);
BW(48 + (1:width), 33:412) = true; % Edges on multiples of 4, so that 0.25 keeps them exact
end

function result = runProgram(testCase, image, varargin)
% Runs a copy of crackwidth.m. An empty image means the sample image.
code = fileread(fullfile(testCase.TestData.root, 'crackwidth.m'));
settings = varargin;
if ~isempty(image)
    file = fullfile(testCase.TestData.folder, 'input.png');
    imwrite(image, file);
    settings = [settings, {'ImageID', file}];
end
settings = [settings, {'fileName2write', fullfile(testCase.TestData.folder, 'statistics.txt')}];
for i = 1:2:numel(settings)
    if ischar(settings{i+1})
        value = ['''' strrep(settings{i+1}, '''', '''''') ''''];
    else
        value = num2str(settings{i+1});
    end
    pattern = ['(?m)^' settings{i} '\s*=[^;]*;'];
    assert(isscalar(regexp(code, pattern)), 'Setting %s not found in crackwidth.m', settings{i});
    code = regexprep(code, pattern, strrep(strrep([settings{i} ' = ' value ';'], '\', '\\'), '$', '\$'));
end
[~, name] = fileparts(tempname);
script = fullfile(testCase.TestData.folder, [name '.m']);
fileID = fopen(script, 'w');
fwrite(fileID, code);
fclose(fileID);
result = runScript(script);
close all
end

function result = runScript(script)
% The program clears this workspace, so its variables are read with eval
run(script);
result.widths = eval('crackWidthscaled');
result.average = eval('averageCrackWidth');
result.maximum = eval('maxCrackWidth');
result.length = eval('crackLengthscaled');
result.map = eval('widthMap');
end
