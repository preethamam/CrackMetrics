function [x, y] = bresenham2(x0,y0,x1,y1)

i = 0;
dx =  abs(x1 - x0);
if (x0<x1)
    sx = 1;
else
    sx = -1;
end
    
dy = -abs(y1 - y0);
if (y0<y1)
    sy = 1;
else
    sy = -1;
end
err = dx + dy;

    while(1)
        i = i + 1;
        if (x0 == x1 && y0 == y1)
            break;
        end

        e2 = 2 * err;

        % EITHER horizontal OR vertical step (but not both!)
        if (e2 > dy) 
            err = err + dy;
            x0  = x0 + sx;

        elseif (e2 < dx)
            err = err + dx;
            y0  = y0 + sy;

        end
        x(i) = x0;
        y(i) = y0;
     end

end

