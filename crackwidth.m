%//%************************************************************************%
%//%*                              Ph.D                                    *%
%//%*                           Crack Package						       *%
%//%*                                                                      *%
%//%*             Name: Preetham Aghalaya Manjunatha    		           *%
%//%*             Submission Date: --/--/2012                              *%
%//%************************************************************************%
%//%*             Viterbi School of Engineering,                           *%
%//%*             Sonny Astani Dept. of Civil Engineering,                 *%
%//%*             University of Southern california,                       *%
%//%*             Los Angeles, California.                                 *%
%//%************************************************************************%
clear; close all; clc;
Start = tic;

% Add project folders to the MATLAB path
projectRoot = setupPaths();

% Improvements to be done
% centerline and crack width line (steep slope) linking use sub-pixel (done)
% crack intersection accurate width
% minimize crack ends centerline skewness

%% Inputs
%--------------------------------------------------------------------------

%--------------------------------------------------------------------------
% Crack detection Anisotropic diffusion parameters
%--------------------------------------------------------------------------
num_iter = 10;
delta_t  = 1/7;
kappa    = 15;
option   = 1;

%--------------------------------------------------------------------------
% Hessian matrix parameters
%--------------------------------------------------------------------------
opt.FrangiScaleRange = [1 20];
opt.FrangiScaleRatio = 1;
opt.FrangiBetaOne    = 0.5;
opt.FrangiBetaTwo    = 25;
opt.BlackWhite       = 1;
opt.verbose          = 0;

%--------------------------------------------------------------------------
% Image parameters
%--------------------------------------------------------------------------
% Image morphological closing switch
morphClose = 0;

thinPrune = 'alex'; % 'conventional', 'alex', 'voronoi', 'FMM'
pruneThresh = 0.1;



% Anisotropic diffusion switch
% 0 --> no filter/ white background image
% 1 --> anisotropic diffusion/Frangi filter
% 2 --> morphological filter
% 3 --> no filter/ black background image

imageAlgotithmSwitch = 3;

% Unit scale of pixel in world units
pixelScale = 1;% * 0.3736; %0.481; 

% Resize factor of the input image, between 0 and 1. 1: full size (most accurate)
% Smaller is faster. pixelScale always refers to the original image; the results are
% corrected for the resizing.
resizeScale = 1;

% File to write output
outputFolder = fullfile(projectRoot, 'results', 'statistics');
if ~exist(outputFolder, 'dir'), mkdir(outputFolder); end
fileName2write = fullfile(outputFolder, 'ZZZ_crackStatistics.txt');

% Moving window size
movWindowSize = 3;

% Moving window type
% 'mean' | 'median'
movWindowType = 'mean';

% Crack width as a distance or a pixel count
% true: true distance | false: pixel count (diagonal cracks measure too narrow)
trueDistanceWidth = false;

% Drop a width line longer than this many times the local crack thickness
% (junction outliers). Inf: keep all
maxWidthRatio = 1.3;

% Skeleton orientation block size
skelOrientBlockSize = 5;

% Crack background
% 'white' | 'black'
BWWF_crackWidthLine_background = 'white';

% Background of the smooth crack width map
% 'white' | 'black'
crackMapBackground = 'black';

% Smoothing length of the crack width map in pixels (larger is smoother)
crackMapSmoothness = 5;

% Show crack lines movie
crackLineMovie = 0;

% Read image
imagefilename = 'crack_A.jpg'; %'sample06_extracted_crack.jpg';
% jahanpaper2013 stillwater_crack_02 ellendale_crack_01 ellendale_crack_02 lion_bike_patio
% ellendale_ally_01 menlo_avenue_02
% Alligator292 sample06_extracted_crack metallic crack 01 LineHorizontal LineVertical
% urbn_mrkt_01 urbn_mrkt_02 lion_bike_parking_02
% Image conversion
ImageID = fullfile(projectRoot, 'data', 'samples', 'crop_A.bmp');
% ImageID = ['..\..\Datasets\Crack stitch\' imagefilename];
% ImageID = ['..\data\others\' imagefilename];
% ImageID = ['..\data\branched\' imagefilename];
[oriheight, oriwidth, bytesppix, Ioriginal, Igray] ...
                        = imconversion2gray (ImageID, 'image_adjust', 'no');
                    
% Igray = rot90(Igray,-1);
% Igray = imresize(Igray, 0.25);
Igray = Ioriginal;

% Resize the image, and find the real size of a pixel after resizing
if (resizeScale ~= 1)
    if islogical(Ioriginal)
        Ioriginal = imresize(double(Ioriginal), resizeScale) > 0.5;
    else
        Ioriginal = imresize(Ioriginal, resizeScale);
    end
    if islogical(Igray)
        Igray = double(Igray);
    end
    Igray = imresize(Igray, resizeScale);
end
pixelSize = pixelScale / resizeScale;

%--------------------------------------------------------------------------
% Blob removal parameters
%--------------------------------------------------------------------------
delsig = 0;

%--------------------------------------------------------------------------
% Jahanshahi Inputs
%--------------------------------------------------------------------------
nmin = 2;       % minimum crack size in pixel (after transformation)
nmax = 40;      % maximum crack size in pixel (after transformation)

% Crack structural length
crackLEN = nmin+2 : nmax+10;  % options:  [1 : max(size(image))] 

% Angle between
anglebetween = [0 45 90 135]; % [0 : delta : 179], use symmetry

%% Anisotropic diffusion to suppress the effect of 
%  background (and textury noise)
%--------------------------------------------------------------------------

if (imageAlgotithmSwitch == 1)
    % Anisotropic diffusion start time
    adTIC = tic;        

    % Anisotropic diffusion function callback
    Im_ad = anisodiff2D(Igray,num_iter,delta_t,kappa,option);

    % Anisotropic diffusion end time
    time_andiff = toc(adTIC);

    % Hessian matrix method for curvature dominant feature extraction
    %--------------------------------------------------------------------------
    % Hessian matrix (Frangi filter) function callback
    Ivessel = frangiFilter2D(Im_ad, opt);

    Ivessel2 = anisodiff2D(Ivessel,num_iter,delta_t,kappa,option);

    % Display the Hessian matrix (Frangi filter) results
    % Ostu's grayscale threshold
    level = graythresh(Ivessel2);

    % Convert to the binary image
    BW = imbinarize(Ivessel2,level);

    % Blob removal
    % Connected components
    CC = bwconncomp(BW);
    S = regionprops(CC,'Area');

    % Normal distribution fit
    [mu_hessian, sigma_hessian] = normfit(cell2mat(struct2cell(S)));

    % Remove smaller area lesser than sigma_morph
    BW2 = bwareaopen(BW, round(delsig * sigma_hessian), 8);

    % Stage I/ first step filter [for orphan/flakey pixela and bridging close neighbors]
    BW2 = filterStageI(BW2);
    
elseif (imageAlgotithmSwitch == 2)
    BW = crackDetectSalembierSinhaJahan ...
                                    (Igray, crackLEN, anglebetween);
    
    % Blob removal
    % Connected components
    CC = bwconncomp(BW);
    S = regionprops(CC,'Area');

    % Normal distribution fit
    [mu_hessian, sigma_hessian] = normfit(cell2mat(struct2cell(S)));
    
    % Remove smaller area lesser than sigma_morph
    BW2 = bwareaopen(BW, round(delsig * sigma_hessian), 8);
elseif (imageAlgotithmSwitch == 0)
    if(bytesppix > 1)
        BW2 = imcomplement(imbinarize(rgb2gray(Ioriginal)));
    else
        BW2 = imbinarize(Ioriginal);
    end
    
elseif (imageAlgotithmSwitch == 3)
    if(bytesppix > 1)
        BW2 = imbinarize(rgb2gray(Ioriginal));
    elseif (bytesppix == 1 && islogical(Ioriginal))
        BW2 = Ioriginal;
    else
        BW2 = imbinarize(Ioriginal);
    end
end

%% Fast marching method centerline extraction
%--------------------------------------------------------------------------
% Image closing
if (morphClose == 1)
    se = strel('disk',5);
    BW4 = imclose(BW2,se);
else
    BW4 = BW2;
end



% Image size
[rows, columns, ~] = size(BW4);

% Skeleton prune threshold
skelPruneThresh = floor(max(rows,columns) * pruneThresh);

% Fill the holes
% BW2 = imfill(BW,'holes');

% Image branch/end points extraction
switch thinPrune
    case 'conventional'
        BWFMM = bwmorph(BW4,'thin',Inf);
    case 'alex'
        BW3 = skeleton(BW4) > skelPruneThresh;
        BWFMM = bwmorph(BW3,'thin',Inf);
    case 'voronoi'
        [BW3, v, e] = voronoiSkel(BW2,'trim',5,'fast',1.23);
        BWFMM = bwmorph(BW3,'thin',Inf);
    case 'FMM'
        % Clock start
        time_FMMskel = tic;

        % Crack centerline using the FMM
        S = skeletonFMM(BW4);

        % Clock start
        time_FMMskel = toc(time_FMMskel);

        % Poplutate the skeleton in binary image
        BWFMM = false(size(BW4));
        for i=1:length(S)
            L=S{i};
            x = round(L(:,1));
            y = round(L(:,2));
            for m = 1:numel(x)
                    BWFMM(x(m),y(m)) = 1;
            end
        end
end
%% Crack normal extraction
%--------------------------------------------------------------------------
% Clock start
time_cracknormal2width = tic;
% Debug only: replaces the computed skeleton with a precomputed one
% BWFMM = imread(fullfile(projectRoot, 'data', 'debugCases', 'binary_skel_python.png'));

% Widths are measured on BW2, the crack before morphological closing
[bresenham_cell, r, c, idx, Orientations, Onormal90, Onormal270, OnrOrient, OncOrient, ...
    Onr90, Onc90, Onr270, Onc270, crackWidthscaled, crackLengthscaled, minCrackWidth, maxCrackWidth, ...
    averageCrackWidth, stdCrackWidth, RMSCrackWidth] = crackAnalysis(BW2, BWFMM, skelOrientBlockSize, ...
                                                        pixelSize, movWindowSize, movWindowType, ...
                                                        trueDistanceWidth, maxWidthRatio);

% Clock end
time_cracknormal2width = toc(time_cracknormal2width);

%% Write output
% Writing the output
writeOutput;

%% Figure(s) display
%--------------------------------------------------------------------------
% Display histogram
figure;
histObj = histogram(crackWidthscaled);
title ('Histogram of the crack thickness');
xlabel('Thickness');
ylabel('Count');
grid on

%--------------------------------------------------------------------------
% Display PDF
[f,xi] = ksdensity(crackWidthscaled,'NumPoints',100,...
                    'support','positive','Function','pdf');
figure
plot(xi,f);
axis tight
title ('PDF of the crack thickness');
xlabel('Thickness');
ylabel('Density');
grid on

%--------------------------------------------------------------------------
% Display CDF
figure
[h,stats] = cdfplot(crackWidthscaled);
axis tight
title ('CDF of the crack thickness');
xlabel('Thickness');
ylabel('Density');
grid on

%--------------------------------------------------------------------------
% Display crack centerline
% redCL = imoverlay(BW4, BWFMM, [1 0 0]);
figure; 
imshow(BW4);
hold on
plot(c,r,'.','Color',[1 0 0]);
title ('Crack centerline');
f1h = findobj(gcf,'type','axes');
hold off

%--------------------------------------------------------------------------
% Find distance map
xx = 1:size(BW4,2);
yy = 1:size(BW4,1);
[X,Y] = meshgrid(xx,yy);
crackDistmapValues = BW4 .* (X+Y);

% Distance map plot
grayCL = imoverlay(BW4, BWFMM, [0.2 0.2 0.2]);
figure;
imagesc(crackDistmapValues); axis equal; axis tight; axis off;
hold on
plot(c,r,'.','Color',[0.5 0.5 0.5]);
myColorMap = jet(256);
myColorMap(1,:) = 0;
colormap(myColorMap); c1 = colorbar;
c1.Label.String = 'Crack Distance Measure';
title ('Crack pixels distance map');
hold off

%--------------------------------------------------------------------------
% Overlay normals to verify
greenCL = imoverlay(BW4, BWFMM, [0 1 0]);
figure,
imshow(BW4);
hold on
plot(c,r,'.','Color',[0 1 0]);
h1 = quiver(c,r,Onc90(idx),-Onr90(idx),'color',[1 0 0]);
h2 = quiver(c,r,Onc270(idx), -Onr270(idx),'color',[0 0 1]);
h3 = quiver(c,r,OncOrient(idx),-OnrOrient(idx),'color',[0.1 0.1 0.1]);
set(h1,'MaxHeadSize',1,'AutoScaleFactor',0.25);
set(h2,'MaxHeadSize',1,'AutoScaleFactor',0.25);
set(h3,'MaxHeadSize',0.5,'AutoScaleFactor',0.025);
hold off
title ('Crack normals visualization');
f2h = findobj(gcf,'type','axes');
linkaxes([f1h,f2h],'xy')

%%
%--------------------------------------------------------------------------
% Plot the crack width factor
BWWidthFactor = zeros(size(BW4));
for m = 1:size(bresenham_cell, 1)
    xnew_array = bresenham_cell{m,1};
    ynew_array = bresenham_cell{m,2};
    for n = 1:numel(xnew_array)
        BWWidthFactor(ynew_array(n),xnew_array(n)) = crackWidthscaled(m);
    end
end


switch BWWF_crackWidthLine_background
    case 'black'
        % Black background with black crack width region
        figure;
        hold on
        h2 = imagesc(flipud(BWWidthFactor)); axis equal; axis tight; axis off;
        set( h2, 'AlphaData', 1);
        myColorMap = jet(256);
        myColorMap(1,:) = 0;
        colormap (myColorMap); 
        c2 = colorbar;
        c2.Label.String = 'Crack Width';
        title ('Crack width variation visualization');
        hold off

    case 'white'
        % Black background with white crack width region
        BW4_dupliate = BW4;
        BWWidthFactor = BWWidthFactor .* (BWWidthFactor>0);

        % set the colormap to be always black and jet
        cmap = [0,0,0;jet(255)];

        % Normalize from nxm matrix to nxmx3 rgb values
        Norm_BWWF = BWWidthFactor;
        Norm_BWWF = round(((Norm_BWWF-min(Norm_BWWF(:))) / (max(Norm_BWWF(:))-min(Norm_BWWF(:))))*(length(cmap)-1)+1);
        imgsc_im = reshape(cmap(Norm_BWWF(:),:),[size(Norm_BWWF),3]);

        % Get the mask for all pixels that are in a but are zero in b
        MaskBW = repmat( (BW4_dupliate > 0 & BWWidthFactor == 0),[1 1 3]);
        imgsc_im(MaskBW) = 1; % assign this pixels with rgb = white
        
        % Plot imagesc 
        figure;
        imagesc(imgsc_im); axis equal; axis tight; axis off;
        colormap(jet); 
        c2 = colorbar;
        c2.Label.String = 'Crack Width';
        caxis([min(min(BWWidthFactor)) max(max(BWWidthFactor))])
        title ('Crack width variation visualization');
end


%%
%--------------------------------------------------------------------------
% Plot the crack width factor center line
BWWidthFactorCL = BWFMM .* BWWidthFactor;
figure;
imagesc(BWWidthFactorCL); axis equal; axis tight; axis off;
myColorMap = jet(256);
myColorMap(1,:) = 0;
colormap(myColorMap); c3 = colorbar;
c3.Label.String = 'Crack Width';
title ('Crack width variation visualization along center line');

%--------------------------------------------------------------------------
% Plot the crack center line tangential and normal orientations angles
CLOTangential = BWFMM .* abs(Orientations);
CLOnormal      = Onormal90;
figure;
subplot(2,1,1)
imagesc(CLOTangential); axis equal; axis tight; axis off;
myColorMap = jet(256);
myColorMap(1,:) = 0;
colormap(myColorMap); c4 = colorbar;
c4.Label.String = 'Tangential Angle (^{\circ})';
title ('Crack tangential angle variation visualization along center line');

subplot(2,1,2)
imagesc(CLOnormal); axis equal; axis tight; axis off;
myColorMap = jet(256);
myColorMap(1,:) = 0;
colormap(myColorMap); c5 = colorbar;
c5.Label.String = 'Normal Angle (^{\circ})';
title ('Crack normal angle variation visualization along center line');

%--------------------------------------------------------------------------
% Single crack width visualization
crackCL = imoverlay(BW4,BWFMM,[1 0 0]);
singlecrackWidth = false(size(BW4));
for i = min(10, size(bresenham_cell, 1)) % The last line if the crack is shorter
        x_bresenham = bresenham_cell{i,1};
        y_bresenham = bresenham_cell{i,2};
        for j = 1:numel(x_bresenham)
            singlecrackWidth(y_bresenham(j), x_bresenham(j)) = 1;
        end
end
crackWidthStrand = imoverlay(crackCL, singlecrackWidth,[0 0 1]);
figure,
imshow(crackWidthStrand);
title ('Rasterization visualization of a single crack width');

%--------------------------------------------------------------------------
% Plot the smooth crack width map over the whole crack area
widthMap = crackWidthMap(BW2, idx, crackWidthscaled, pixelSize, crackMapSmoothness);
crackWidthMapVisualize(widthMap, crackMapBackground);

%--------------------------------------------------------------------------
% Plot the crack lines movie
if(crackLineMovie)
    figure; %#ok<UNRCH>
    imshow(greenCL);
    hold on
    for m = 1:size(bresenham_cell, 1)
        xnew_array = bresenham_cell{m,1};
        ynew_array = bresenham_cell{m,2};

        % Plotting
        plot(xnew_array,ynew_array)
        drawnow;
    end
    title ('Crack width lines movie');
    hold off
end
%--------------------------------------------------------------------------

%% End
%--------------------------------------------------------------------------
Runtime = toc(Start);
