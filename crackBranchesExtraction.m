%//%************************************************************************%
%//%*                              Ph.D                                    *%
%//%*                         Crack DeBranch						       *%
%//%*                                                                      *%
%//%*             Name: Preetham Aghalaya Manjunatha    		           *%
%//%*             Submission Date: --/--/2018                              *%
%//%************************************************************************%
%//%*             Viterbi School of Engineering,                           *%
%//%*             Sonny Astani Dept. of Civil Engineering,                 *%
%//%*             University of Southern california,                       *%
%//%*             Los Angeles, California.                                 *%
%//%************************************************************************%
clear; close all; clc;
Start = tic;
tic;

% Add project folders to the MATLAB path
projectRoot = setupPaths();
%% Inputs
%--------------------------------------------------------------------------

%--------------------------------------------------------------------------
% Crack detection Anisotropic diffusion parameters
%--------------------------------------------------------------------------
num_iter = 5;
delta_t  = 1/7;
kappa    = 15;
option   = 1;

%--------------------------------------------------------------------------
% Hessian matrix parameters
%--------------------------------------------------------------------------
opt.FrangiScaleRange = [1 30];
opt.FrangiScaleRatio = 2;
opt.FrangiBetaOne    = 0.5;
opt.FrangiBetaTwo    = 25;
opt.BlackWhite       = 1;
opt.verbose          = 0;

%--------------------------------------------------------------------------
% Image parameters
%--------------------------------------------------------------------------
% Image morphological closing switch
% 0-off | 1-on
morphClose = 0;

% Anisotropic diffusion switch
% 0 --> no filter/ white background image
% 1 --> anisotropic diffusion/Frangi filter
% 2 --> morphological filter
% 3 --> no filter/ black background image
imageAlgotithmSwitch = 1;

%Resize scale parameter
resize_scale = 0.25;

% Unit scale of pixel in world units
pixelScale = 1;% * 0.3736; %0.481; 

% Moving window size
movWindowSize = 3;

% Skeleton orientation block size
skelOrientBlockSize = 5;

% Crack background
% 'white' | 'black'
BWWF_crackWidthLine_background = 'white';

% Show crack lines movie
crackLineMovie = 0;

% Read image
% Image file names
% jahanpaper2013 stillwater_crack_02 ellendale_crack_01 ellendale_crack_02
% ellendale_ally_01 ellendale_ally_02 menlo_avenue_01 menlo_avenue_02
% Alligator292 sample06_extracted_crack metallic crack 01 LineHorizontal LineVertical
% urbn_mrkt_01 urbn_mrkt_02 lion_bike_parking_02 20180604_235421217_iOS
imagefilename = 'Alligator292.jpg'; %'ellendale_crack_02.jpg'; %'ellendale_crack_01.jpg';

% 'lion_bike_parking_03.jpg' 'lion_bike_parking_05.jpg' 'lion_bike_parking_08.jpg';

% Image conversion
% ImageID = ['..\data\others\' imagefilename];
ImageID = ['..\data\branched\Preetham\' imagefilename];
% ImageID = ['..\data\stranded\' imagefilename];
% ImageID = ['..\data\crack stitch\' imagefilename];

[oriheight, oriwidth, bytesppix, Ioriginal, Igray] ...
                        = imconversion2gray (ImageID, 'image_adjust', 'no');
                    
% Igray = rot90(Igray,-1);
Igray = imresize(Igray, resize_scale);

Classifier_folder = '..\..\..\Team Work\Team RoboCRACK\Program\2020-01-05\src\hybrid';

%--------------------------------------------------------------------------
% Blob removal parameters
%--------------------------------------------------------------------------
delsig = .1;

%--------------------------------------------------------------------------
% Image patch size
%--------------------------------------------------------------------------
inpstruct.blockSizeR  = 20000;
inpstruct.blockSizeC  = 20000;

%--------------------------------------------------------------------------
% Classifier required to filter blobs
%--------------------------------------------------------------------------
% Use classsifier   - 'classifier'
% Bypass classsifier - 'classifier_bypass'
inpstruct.CLASSIFIER_REQUIRED = 'classifier';

% Label matrix generator type
inpstruct.labelMatixType = 'testing';
warning('off','all');

% Post-processing using circularity index
inpstruct.postprocess = 1;
inpstruct.circularity_threshold = [0.02 0.2];  %image 356 [0.005 0.4]
inpstruct.post_process_Type = 'circularity';  % 'circularity' | 'circ_branchpoint_holes'

%--------------------------------------------------------------------------
% Crack/non-crack decider parameters
%--------------------------------------------------------------------------
inpstruct.non_crack_class         = 1;
inpstruct.crack_class             = 2;
inpstruct.CC_overlap_percent      = 0.5; %[0 1]

%--------------------------------------------------------------------------
% Jahanshahi Inputs
%--------------------------------------------------------------------------
nmin = 1;       % minimum crack size in pixel (after transformation)
nmax = 100;      % maximum crack size in pixel (after transformation)

% Crack structural length
crackLEN = 100:5:800; %nmin+2 : nmax+10;  % options:  [1 : max(size(image))] 

% Angle between
anglebetween = [0 45 90 135]; % [0 : delta : 179], use symmetry

%--------------------------------------------------------------------------
% Trained classifier files
%--------------------------------------------------------------------------
% Well trained lots of TP and a very few FN
%--------------------------------------------------------------------------
%{
ANN_classifier_hybrid = 'ZZZ_MdlANN_LongShort_5JahanFeatures_rot5_90_hybrid_948060.mat';
KNN_classifier_hybrid = 'ZZZ_MdlKNN_LongShort_5JahanFeatures_rot5_90_hybrid_948060.mat';
SVM_classifier_hybrid = 'ZZZ_MdlSVM_LongShort_5JahanFeatures_rot5_90_hybrid_948060.mat';

ANN_classifier_morpho = 'ZZZ_MdlANN_LongShort_5JahanFeatures_rot5_90_morpho_948060.mat';
KNN_classifier_morpho = 'ZZZ_MdlKNN_LongShort_5JahanFeatures_rot5_90_morpho_948060.mat';
SVM_classifier_morpho = 'ZZZ_MdlSVM_LongShort_5JahanFeatures_rot5_90_morpho_948060.mat';
%}

%--------------------------------------------------------------------------
% Not well trained lots of FN
%--------------------------------------------------------------------------
%{
% ANN_classifier_hybrid = 'ZZZ_MdlANN_LongShort_5JahanFeatures_unique_JahanSyn_hybrid_902659.mat';
% KNN_classifier_hybrid = 'ZZZ_MdlKNN_LongShort_5JahanFeatures_unique_JahanSyn_hybrid_902659.mat';
% SVM_classifier_hybrid = 'ZZZ_MdlSVM_LongShort_5JahanFeatures_unique_JahanSyn_hybrid_902659.mat';
%
ANN_classifier_hybrid = 'ZZZ_MdlANN_LongShort_5JahanFeatures_rot5_90_JahanSyn_hybrid_949260.mat';
KNN_classifier_hybrid = 'ZZZ_MdlKNN_LongShort_5JahanFeatures_rot5_90_JahanSyn_hybrid_949260.mat';
SVM_classifier_hybrid = 'ZZZ_MdlSVM_LongShort_5JahanFeatures_rot5_90_JahanSyn_hybrid_949260.mat';

ANN_classifier_morpho = 'ZZZ_MdlANN_LongShort_5JahanFeatures_rot5_90_morpho_948060.mat';
KNN_classifier_morpho = 'ZZZ_MdlKNN_LongShort_5JahanFeatures_rot5_90_morpho_948060.mat';
SVM_classifier_morpho = 'ZZZ_MdlSVM_LongShort_5JahanFeatures_rot5_90_morpho_948060.mat';
%}

%--------------------------------------------------------------------------
% Well trained lots of TP and a very few FP
%--------------------------------------------------------------------------
%{
ANN_classifier_hybrid = 'ZZZ_MdlANN_LongShort_5JahanFeatures_unique.mat';
KNN_classifier_hybrid = 'ZZZ_MdlKNN_LongShort_5JahanFeatures_unique.mat';
SVM_classifier_hybrid = 'ZZZ_MdlSVM_LongShort_5JahanFeatures_unique.mat';

ANN_classifier_morpho = 'ZZZ_MdlANN_LongShort_5JahanFeatures_rot5_90_morpho_948060.mat';
KNN_classifier_morpho = 'ZZZ_MdlKNN_LongShort_5JahanFeatures_rot5_90_morpho_948060.mat';
SVM_classifier_morpho = 'ZZZ_MdlSVM_LongShort_5JahanFeatures_rot5_90_morpho_948060.mat';
%}


ANN_classifier_hybrid = 'ZZZ_MdlANN_LongShort_5JahanFeatures_rot5_90_JahanSyn_hybrid_949260.mat';
KNN_classifier_hybrid = 'ZZZ_MdlKNN_LongShort_5JahanFeatures_rot5_90_JahanSyn_hybrid_949260.mat';
SVM_classifier_hybrid = 'ZZZ_MdlSVM_LongShort_5JahanFeatures_rot5_90_JahanSyn_hybrid_949260.mat';

ANN_classifier_morpho = 'ZZZ_MdlANN_LongShort_5JahanFeatures_rot5_90_JahanSyn_morpho_949260.mat';
KNN_classifier_morpho = 'ZZZ_MdlKNN_LongShort_5JahanFeatures_rot5_90_JahanSyn_morpho_949260.mat';
SVM_classifier_morpho = 'ZZZ_MdlSVM_LongShort_5JahanFeatures_rot5_90_JahanSyn_morpho_949260.mat';
%}
%% Anisotropic diffusion to suppress the effect of
%  background (and textury noise)
%--------------------------------------------------------------------------
% Load ANN, KNN and SVM kernels
load (fullfile(Classifier_folder,ANN_classifier_hybrid),'net');
load (fullfile(Classifier_folder,KNN_classifier_hybrid),'MdlKNN');
load (fullfile(Classifier_folder,SVM_classifier_hybrid),'MdlSVM');
    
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
    
    % Stage I/ first step filter [for orphan/flakey pixela and bridging close neighbors]
    BW2 = filterStageI(BW2);
    
    % Load ANN, KNN and SVM kernels
    load (fullfile(Classifier_folder,ANN_classifier_morpho),'net');
    load (fullfile(Classifier_folder,KNN_classifier_morpho),'MdlKNN');
    load (fullfile(Classifier_folder,SVM_classifier_morpho),'MdlSVM');
        
elseif (imageAlgotithmSwitch == 0)
    if(bytesppix > 1)
        BW2 = imcomplement(imbinarize(rgb2gray(imresize(Ioriginal,resize_scale))));
    else
        BW2 = imbinarize(Ioriginal);
    end
    
elseif (imageAlgotithmSwitch == 3)
    if(bytesppix > 1)
        BW2 = imbinarize(rgb2gray(imresize(Ioriginal,resize_scale)));
    else
        BW2 = imbinarize(Ioriginal);
    end
end

%% Morphological closing
%--------------------------------------------------------------------------
% Image closing
if (morphClose == 1)
    se = strel('disk',5);
    BW4 = imclose(BW2,se);
else
    BW4 = BW2;
end

%% Debranching
%--------------------------------------------------------------------------
%
% Igray = [];
thinPruneMethod = 'voronoi';  % conventional | alex | voronoi
thinPruneThresh = 0.15;
figShow = 'yes';
Igray   = uint8(Igray);

% Debrancher callback
% [debranchedImage, branchFilledImage] = crackDeBrancher(Igray,BW4,thinPruneMethod,...
%                                                         thinPruneThresh, figShow);
                                                    
% [debranchedImage, branchFilledImage] = crackDeBrancherBP2EPLengthConstraint(Igray,BW4,thinPruneMethod,...
%     thinPruneThresh, 5, 'yes');                                                   

% [debranchedImage, branchFilledImage] = crackDeBrancherBP2EPnBPLengthConstraint(Igray,BW4,thinPruneMethod,...
%     thinPruneThresh,30,figShow);
% BW4 = imread('D:\OneDrive\Team Work\Team CrackWIDTH\errors\weirdcase_01.bmp');
[debranchedImage, branchFilledImage,anyBranches] = crackDeBrancherBP2EPnBPLengthConstraintFeb2019(Igray,BW4,thinPruneMethod,...
    thinPruneThresh, 35, 5, figShow);
    
%% Classifier for outliers rejection
%--------------------------------------------------------------------------
load(fullfile(projectRoot, 'data', 'tform.mat'))
if(strcmp(anyBranches,'yes'))
    [ANNim,KNNim,SVMim,BW_image] ...
        = classifierOutput (inpstruct,Igray,BW4,debranchedImage,...
                            branchFilledImage,figShow, MdlKNN, MdlSVM, net);
else
    [ANNim,KNNim,SVMim,BW_image] ...
        = classifierOutput (inpstruct,Igray,BW4,BW4,...
                            branchFilledImage,figShow, MdlKNN, MdlSVM, net);
end

toc

%%
%{

[filepath,filename,ext]  = fileparts(imagefilename);

imwrite(ANNim,['hybrid_crack_bw_2', filename, '_.bmp'])

% imwrite(imoverlay(Igray, ANNim, [1 0 0]), ['hybrid_crack_', filename, '_.jpg'])

%%
load(fullfile(projectRoot, 'data', 'tform.mat'))
outputView = imref2d(size(Igray));
recovered  = imwarp(ANNim, tform, 'OutputView', outputView);

%%
imwrite(recovered,'crack_B_recovered.bmp')

%}

%%
%{

imwrite(imoverlay(recovered, recovered, [0 1 0]), ['hybrid_crack_', filename, '_sigma30_recovered.jpg'])

% Overall TPFPFN pixels
binary_original  = imread('hybrid_crack_crack_A_sigma30_recovered.jpg');
binary_recovered = imread('hybrid_crack_crack_B_sigma30_recovered.jpg');

figure; imshow(binary_original); hold on;
h1 = imshow(binary_recovered); 
title('Recovered overlay');
set(h1, 'AlphaData', 0.5); % .5 transparency
iptsetpref('ImshowBorder','tight');
saveas(gcf,'original_recovered_overlay.jpg')
%}

%%
%{
bw_A = imread('hybrid_crack_bw_1crack_A_.bmp');
bw_B = imread('crack_B_recovered.bmp');

statsB = regionprops(bw_B,'BoundingBox');
bbox = cat(1, statsB.BoundingBox);

crop_A = imcrop(bw_A,bbox);
imwrite(crop_A,'crop_A.bmp')

crop_B = imcrop(bw_B,bbox);
imwrite(crop_B,'crop_B.bmp')

%}
%% End
%--------------------------------------------------------------------------
Runtime = toc(Start);
