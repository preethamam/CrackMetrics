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

%% Inputs
%--------------------------------------------------------------------------
I = zeros(200, 800);

% Image mid
lineDepth_Horizontal = 10;
lineDepth_Vertical = 50;
linelength = 0;

%% Line limits
% Image horizontal
rowMid_Horizontal = round(size(I,1)/2);
rowTop_Horizontal = round(rowMid_Horizontal - lineDepth_Horizontal/2);
rowBottom_Horizontal = round(rowMid_Horizontal + lineDepth_Horizontal/2);

% Image horizontal
colMid_Vertical   = round(size(I,2)/2);
colLeft_Vertical  = round(colMid_Vertical - lineDepth_Vertical/2);
colRight_Vertical = round(colMid_Vertical + lineDepth_Vertical/2);

%%
lineHoriCoordinates_x = 1:size(I,2);
lineHoriCoordinates_y = rowTop_Horizontal:rowBottom_Horizontal;

lineVerCoordinates_x = colLeft_Vertical:colRight_Vertical;
lineVerCoordinates_y = 1:size(I,1);

I(lineHoriCoordinates_y,lineHoriCoordinates_x) = 1;
imwrite(I,'..\data\LineHorizontal_10pixwide.bmp','bmp');

% I(lineVerCoordinates_y,lineVerCoordinates_x) = 1;
% imwrite(I,'..\data\LineVertical.jpg','jpg');

%% End
%--------------------------------------------------------------------------
Runtime = toc(Start);
