function [optSeamMask, seamEnergy] = findOptSeam3(energy)
% finds optimal seam using longest distance
% returns mask with 0 mean a pixel is in the seam

    % find M for vertical seams
    % for vertical - use I`
    M = padarray(energy, [0 1], realmax('double')); % to avoid handling border elements
    mat = M;
    
    optSeamMask = zeros(size(energy), 'uint8');

% // To find max val in first row
seamEnergy = -1;
    for i = 1 : size(M,2)
        seamEnergy = max(res, mat(1,i));
    end

        for i = 1 : size(mat,1)

            seamEnergy = -1;
            for j = 1 : size(mat,2)

    %             // When all paths are possible
                if (j > 1 && j < size(mat,2) - 2)
                    mat(i,j)  = mat(i,j) + max([mat(i - 1,j) mat(i - 1, j - 1) mat(i - 1, j + 1)]);
                    optSeamMask(i,j) = 1;
                    
    %             // When diagonal right is not possible
                elseif (j > 1)
                    mat(i,j)  = mat(i,j) + max(mat(i - 1, j), mat(i - 1, j - 1));
                    optSeamMask(i,j) = 1;

    %             // When diagonal left is not possible
                elseif (j < size(mat,2) - 2)
                    mat(i,j)  = mat(i,j) + max(mat(i - 1,j), mat(i - 1,j + 1));
                    optSeamMask(i,j) = 1;
                end

    %             // Store max path sum
                seamEnergy = max(mat(i,j), seamEnergy);
                
            end
        end
end