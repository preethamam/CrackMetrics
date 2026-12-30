% Digital differential analyzer (DDA) Algorithm implementation
% Won't draw anything if x1, y1 and x2, y2 line coordinates are equal (is a point)
%  
% On the internet I found some DDA algortihms, that were not working propely,
% taken some ideas from Akshay Upadhyay (http://www.cprogramto.com/c-program-for-dda-algorithm/)
% and  Chandan Kumar (https://se.mathworks.com/matlabcentral/fileexchange/25524-line-drawing-by-dda/content/DDA_Line.m)
% And implemented my own DDA algorithm version. Feel free to modify it.

% set fixed axis, so take that into consideration. Draw lines which range x range from -5 to 5 and y range from -5 to 5

function [xc,yc] = dda(x1, y1, x2, y2) 
    dx = abs(x2 - x1);
    dy = abs(y2 - y1);
    
    if dx == 0 && dy == 0
        return;
    end
    
    signX = sign(x2-x1);
    signY = sign(y2-y1);

    if dx >= dy
        pixel = dx;
    else
        pixel = dy;
    end

    dx = dx/pixel;
    dy = dy/pixel;

    x = x1;
    y = y1;

    i = 0;
    
    while i <= pixel        
        x = x + dx*signX;
        y = y + dy*signY;
        i = i + 1;
        
        xc(i) = round(x);
        yc(i) = round(y);
    end
end