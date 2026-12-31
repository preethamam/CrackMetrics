function mycell = crackWidthLocation( x,y,angle,BW,insideOnly )
% CRACKWIDTHLOCATION Steps from a centerline pixel to the crack edge.
%
% Inputs:
%   x, y        - Column and row of the centerline pixel.
%   angle       - Direction in degrees.
%   BW          - Binary image, crack = 1.
%   insideOnly  - true:  the points start at (x,y) and end at the last pixel inside
%                        the crack.
%                 false: the points end at the first pixel outside the crack, so
%                        widths read about two pixels high. This is the default, so
%                        that scripts written before the option keep their results.
%
% Outputs:
%   mycell      - {1,1}: x-coordinates, {2,1}: y-coordinates.

if nargin < 5
    insideOnly = false;
end
    
% Variables initialization
lineLength = 1;
yzeroflag = 0; xzeroflag = 0;
ymaxflag  = 0; xmaxflag = 0;
if insideOnly
    xnew_array = x; ynew_array = y;
end

% Loop through pixels
while(1)
    if ~(angle == 180 || angle == 360)
        xnew_width1 = floor(x + lineLength * -cosd(angle));
        ynew_width1 = floor(y + lineLength * sind(angle));
    else
        if (angle == 180)
            xnew_width1 = x - lineLength;
            ynew_width1 = y;
        elseif (angle == 360)
            xnew_width1 = x + lineLength;
            ynew_width1 = y;
        end
    end

    % Image size limit conditions check
    if(ynew_width1 == 0 || ynew_width1 < 0)
        ynew_width1 = 1;
        yzeroflag = 1;
    end
    if(xnew_width1 == 0 || xnew_width1 < 0)
        xnew_width1 = 1;
        xzeroflag = 1;
    end
    if(ynew_width1 > size(BW,1))
        ynew_width1 = size(BW,1);
        ymaxflag = 1;
    end
    if(xnew_width1 > size(BW,2))
        xnew_width1 = size(BW,2);
        xmaxflag = 1;
    end

    % Store location values
    if ~insideOnly
        xnew_array(lineLength) = xnew_width1;
        ynew_array(lineLength) = ynew_width1;
    elseif BW(ynew_width1,xnew_width1) ~= 0
        xnew_array(end+1) = xnew_width1; %#ok<AGROW>
        ynew_array(end+1) = ynew_width1; %#ok<AGROW>
    end

    % Break statement
    if(BW(ynew_width1,xnew_width1) == 0 || ...
            yzeroflag == 1 || xzeroflag ==1 ||...
            ymaxflag  == 1 || xmaxflag == 1 || ...
            lineLength > max(size(BW)))
        break;
    end

    % Line increment
    lineLength = lineLength + 1;
end
    
% Store location as cell array
mycell{1,1} = xnew_array;
mycell{2,1} = ynew_array;
end

