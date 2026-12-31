function tests = testMeasurement
% TESTMEASUREMENT Tests the width measurement on shapes with a known answer.
%
% Run all tests from the project folder with runtests('tests').

tests = functiontests(localfunctions);
end

function setupOnce(testCase)
testCase.TestData.path = path;
addpath(fileparts(fileparts(mfilename('fullpath'))));
setupPaths();
end

function teardownOnce(testCase)
path(testCase.TestData.path);
end

function w = widths(BW, skel, window, type, trueDistance, ratio)
    if nargin < 3, window = 1; end
    if nargin < 4, type = 'mean'; end
    if nargin < 5, trueDistance = false; end
    if nargin < 6, ratio = 1.3; end
    [~,~,~,~,~,~,~,~,~,~,~,~,~,w] = crackAnalysis(BW, skel, 5, 1, window, type, trueDistance, ratio);
end

function testStraightBars(~)
    for w = [1 2 3 4 8 9]
        BW = false(60, 200); BW(20 + (1:w), 20:180) = true;
        skel = false(60, 200); skel(20 + ceil(w/2), 30:170) = true;
        assert(all(widths(BW, skel) == w), 'Horizontal bar of width %d', w);
        assert(all(widths(BW', skel') == w), 'Vertical bar of width %d', w);
    end
end

function testImageBorder(~)
    skel = false(8, 100); skel(4, :) = true;
    assert(all(widths(true(8, 100), skel) == 8), 'Crack touching the image border');
end

function testTiltedBars(~)
    [X, Y] = meshgrid(1:300, 1:300);
    for w = [4 8 20]
        for angle = [0 15 30 45 60 90 120 135 150]
            across = (X - 150.3) * sind(angle) + (Y - 150.3) * cosd(angle);
            along = (X - 150.3) * cosd(angle) - (Y - 150.3) * sind(angle);
            BW = abs(across) < w/2 & abs(along) < 100;
            skel = bwmorph(BW, 'thin', Inf) & abs(along) < 70;
            count = widths(BW, skel);
            distance = widths(BW, skel, 1, 'mean', true);
            assert(~any(isnan(count)), 'Line wrongly dropped: width %d at %d degrees', w, angle);
            expected = w * max(abs(sind(angle)), abs(cosd(angle)));
            assert(abs(mean(count) - expected) <= 1, 'Pixel count: width %d at %d degrees', w, angle);
            assert(abs(mean(distance) - w) <= 1.5, 'True distance: width %d at %d degrees', w, angle);
        end
    end
end

function testNearbyCracks(~)
    [BW, skel, r] = twoCracks;
    for type = {'mean', 'median'}
        w = widths(BW, skel, 5, type{1});
        assert(all(w(r == 21) == 4) && all(w(r == 65) == 12), 'Smoothing mixes two cracks');
    end
end

function testGaps(~)
    [BW, skel] = twoCracks;
    BW(:, 100:103) = false;
    assert(nnz(isnan(widths(BW, skel, 3))) == 8, 'Gap points must be NaN');
end

function testBluntEnds(~)
    % Only the gap has no width; lines next to blunt ends must be kept
    for w = [1 2 4 8 12 20 31]
        BW = false(60, 200); BW(20 + (1:w), 10:190) = true; BW(:, 100:103) = false;
        skel = false(60, 200); skel(20 + ceil(w/2), 10:190) = true;
        [~, c] = find(skel);
        a = widths(BW, skel); b = widths(BW', skel');
        assert(isequal(c(isnan(a)), (100:103)'), 'Horizontal blunt end, width %d', w);
        assert(nnz(isnan(b)) == 4, 'Vertical blunt end, width %d', w);
        assert(all(a(~isnan(a)) == w) && all(b(~isnan(b)) == w), 'Width at a blunt end, width %d', w);
    end
end

function testLineCrossesBackground(~)
    % A width line in a ragged crack can cross a background pixel that no circle contains
    BW = logical([1 0 1 1 0 0 0 0
                  1 0 1 0 0 0 0 0
                  1 0 0 1 1 0 0 0
                  0 1 0 1 1 0 0 0
                  1 0 1 0 0 0 0 0]);
    skel = bwmorph(BW, 'thin', Inf);
    a = widths(BW, skel, 3, 'mean', false, 1.3);
    assert(numel(a) == nnz(skel), 'One width per centerline pixel');
    assert(crackThickness(double(bwdist(~BW)), 6) == 0, 'No circle contains this background pixel');
end

function testShortCracks(~)
    % Centerlines of 0 to 5 pixels in a crack 3 px wide
    for n = 0:5
        BW = false(20); BW(9:11, 6:5+n) = true;
        skel = false(20); skel(10, 6:5+n) = true;
        a = widths(BW, skel); b = widths(BW', skel');
        assert(numel(a) == n && numel(b) == n, 'One width per pixel, %d pixels', n);
        if n >= 2 % a single pixel has no direction
            assert(all(a == 3) && all(b == 3), 'Width of a crack with %d pixels', n);
        end
    end
end

function [BW, skel, r] = twoCracks
    BW = false(100, 200); BW(20:23, 10:190) = true; BW(60:71, 10:190) = true;
    skel = false(100, 200); skel(21, 20:180) = true; skel(65, 20:180) = true;
    [r, ~] = find(skel);
end

function testJunctions(~)
    % A 10 px crack with a 6 px side branch
    for slope = [0 0.5 1]
        for len = [8 20 60]
            BW = false(200, 200); BW(10:190, 96:105) = true;
            for k = 0:len
                y = round(100 - slope * k); BW(y:y+5, 105 + k) = true;
            end
            skel = bwmorph(BW, 'thin', Inf);
            assert(max(widths(BW, skel)) <= 14, 'Junction outlier: slope %g, length %d', slope, len);
        end
    end
end

function testBranchOrder(~)
    rng(1);
    for k = 1:40
        skel = bwmorph(imgaussfilt(rand(150), 3) > 0.5, 'thin', Inf);
        branches = skeletonBranches(skel);
        [r, c] = find(skel);
        assert(isequal(sort(vertcat(branches{:})), (1:numel(r))'), 'Each pixel must be in one branch');
        for i = 1:numel(branches)
            b = branches{i};
            assert(all(max(abs(diff(r(b))), abs(diff(c(b)))) == 1), 'Branch pixels must be neighbours');
        end
    end
    assert(isempty(skeletonBranches(false(5))), 'Empty skeleton');
end

function testMapSeparatesCracks(~)
    BW = false(80, 200); BW(10:15, :) = true; BW(18:37, :) = true;
    skel = false(80, 200); skel(12, :) = true; skel(27, :) = true;
    [r, ~] = find(skel);
    map = crackWidthMap(BW, find(skel), 6 * (r == 12) + 20 * (r == 27), 1);
    assert(isequal(~isnan(map), BW), 'Map must cover the crack exactly');
    assert(max(abs(map(10:15, :) - 6), [], 'all') < 1e-6, 'Map mixes cracks');
    assert(max(abs(map(18:37, :) - 20), [], 'all') < 1e-6, 'Map mixes cracks');
end

function testMapFollowsWedge(~)
    BW = false(120, 300);
    for c = 1:300
        BW(round(55 - c/10):round(65 + c/10), c) = true;
    end
    skel = false(120, 300); skel(60, :) = true;
    w = sum(BW)';
    map = crackWidthMap(BW, find(skel), w, 1);
    expected = repmat(w', 120, 1);
    assert(mean(abs(map(BW) - expected(BW))) < 1, 'Map does not follow the wedge');
    half = crackWidthMap(BW, find(skel), w / 2, 0.5);
    assert(max(abs(half(BW) - map(BW) / 2)) < 1e-6, 'Map must scale with pixelScale');
end

function testMapSpecialCases(~)
    BW = false(30); BW(5, 5) = true; BW(10:20, 8:25) = true; BW(14:16, 14:16) = false;
    map = crackWidthMap(BW, zeros(0, 1), zeros(0, 1), 1);
    assert(isequal(~isnan(map), BW), 'Map without any measured width');
    assert(all(isnan(crackWidthMap(false(5), [], [], 1)), 'all'), 'Map of an empty image');
    assert(all(isfinite(crackWidthMap(true(20, 50), [], [], 1)), 'all'), 'Map of a full image');
end
