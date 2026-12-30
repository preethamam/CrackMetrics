function [RGB] = bwLabel2RGB(BW,cmap,zerocolor)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here

CC = bwconncomp(BW,8);
L = labelmatrix(CC);
RGB = label2rgb(L,cmap,zerocolor);
end

