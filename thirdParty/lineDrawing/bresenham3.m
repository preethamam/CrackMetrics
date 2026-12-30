function [xc, yc] = bresenham3(x0,y0,x1,y1)

if (abs(y1-y0) > abs(x1-x0))       % If the line is steep                                
    x0 = y0;
    y0 = x0; 
    x1 = y1;
    y1 = x1;% then it would be converted to 
end

if(x0 >x1)
    temp1 = x0; 
    x0 = x1; 
    x1 = temp1;
    temp2 = y0; 
    y0 = y1; 
    y1 = temp2;
end
dx = abs(x1 - x0);                              % Distance to travel in x-direction
dy = abs(y1 - y0);                               % Distance to travel in y-direction
sx = sign(x1 - x0);                              % sx indicates direction of travel in X-dir
sy = sign(y1 - y0);                              % Ensures positive slope line

x = x0;
y = y0;                                          % Initialization of line
param = 2*dy - dx ; 

% Initialization of error parameter
for i = 1:dx                                   % FOR loop to travel along X
    param = param + 2*dy;                        % parameter value is modified
    if (param >0)                                % if parameter value is exceeded
        y = y +1*sy;                             % then y coordinate is increased
        param = param - 2*(dx);                  % and parameter value is decreased   
    end
    x = x + 1*sx;                                % X-coordinate is increased for next point
    xc(i) = x;                                  % Saving in matrix form for plot
    yc(i) = y;
end
end