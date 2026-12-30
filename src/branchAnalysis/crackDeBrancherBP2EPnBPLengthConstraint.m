function [debranchedImage, branchFill] = crackDeBrancherBP2EPnBPLengthConstraint(Igray,BW,thinPrune,...
    pruneThresh,branchlengthThreshold, showFigure,ImageID)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here


% BW = imread('im450.bmp');

% Image size
[rows, columns, ~] = size(BW);

% Skeleton prune threshold
skelPruneThresh = floor(max(rows,columns) * pruneThresh);

% se = strel('disk', 5);
% BW = imopen(BW,se);

% figure(5); imshow(BW)

BW2 = imfill(BW,'holes');
% figure; imshow(BW2);


% Image branch/end points extraction
switch thinPrune
    case 'conventional'
        BW_thin = bwmorph(BW2,'thin',Inf);
    case 'alex'
        tic
        BW3 = skeleton(BW2) > skelPruneThresh;
        toc
        BW_thin = bwmorph(BW3,'thin',Inf);
    case 'voronoi'
        tic
        [BW3, v, e] = voronoiSkel(BW2,'trim',5,'fast',1.23);
        toc
        BW_thin = bwmorph(BW3,'thin',Inf);
end

% BW_thin = imread('Weirdest_crack.bmp');

BW_bp   = bwmorph(BW_thin,'branchpoints');
[rowBP, colBP] = find(BW_bp);
branchPts    = [rowBP, colBP]; %#ok<*NASGU>

BW_ep   = bwmorph(BW_thin, 'endpoints');
[rowEP, colEP] = find(BW_ep);
endPts       = [rowEP, colEP];

figure(1); 
subplot(1,3,1); imshow(Igray);
subplot(1,3,2); imshow(BW2);
subplot(1,3,3); imshow(BW_thin);


tic
bpDetectionV7Matlab(ImageID,BW_thin);
toc

debranchedImage = [];
branchFill = [];

%
figure; imshow(BW_thin);
hold on ; 
if ~(isempty(branchPts))
    plot(branchPts(:,2),branchPts(:,1),'rx');
    plot(endPts(:,2),endPts(:,1),'*');
    legend('Branch points','End points')
else
    plot(endPts(:,2),endPts(:,1),'*');
    legend('End points')
end
    
% Initialization
allBranches_Count = zeros(size(rowBP));

% Find number of intersections
for i = 1:length(rowBP)
   bpi = rowBP(i);
   bpj = colBP(i);
   
   W = BW_thin(bpi,bpj-1);
   E = BW_thin(bpi,bpj+1);
   
   N = BW_thin(bpi-1,bpj);
   S = BW_thin(bpi+1,bpj);
   
   NE = BW_thin(bpi-1,bpj+1);
   SE = BW_thin(bpi+1,bpj+1);
   
   NW = BW_thin(bpi-1,bpj-1);
   SW = BW_thin(bpi+1,bpj-1);
   
   allBranches_Count(i) = N+E+W+S+NE+SE+NW+SW; 
end

% BP2EP BP2BP traverse points
% Initializations
non_visited_points = endPts;
visited_matrix = false(size(BW_thin));
current_strand = false;
ParentPoints = {};
count_strandCollection = 1;
count_strand = 1;
count_nonVisitPoints = 1;
count_parentPoints = 1;

% Traversing
while(~isempty(non_visited_points))

current_point = non_visited_points(end,:);
non_visited_points = non_visited_points(1:end-1,:);
    
    if(~visited_matrix(current_point(1), current_point(2)))
		
        visited_matrix(current_point(1), current_point(2)) = true;
        [neighbour_points, count] = detect_neighbour_points(BW_thin, current_point, visited_matrix);

        if count == 1
            %#case where we are starting from end points
            if (current_strand == false)
                current_strand = true; 
                strand(count_strand,:) = current_point;
                count_strand = count_strand + 1;
                non_visited_points = [non_visited_points; neighbour_points];

            %#case when we are ending towards 
            else
                strand(count_strand,:) = current_point;
                strand_collection{count_strandCollection} = strand(1:count_strand,:);

                count_strand = 1;
                count_strandCollection = count_strandCollection + 1;
                current_strand = false;
            end
        end

        if count > 2
            branch_point_flag = false;

            % Intersect two arrays and obtain the BP reached 
            C = intersect(branchPts,current_point,'stable','rows');

            if(~isempty(C))
                branch_point_flag = true;
            end

            % #case when we are ending to branch point and the point is not branch point
            if (~branch_point_flag && current_strand == true)
                strand(count_strand,:) = current_point;
                count_strand = count_strand + 1;

                for k = 1:size(neighbour_points,1)
                    % Intersect two arrays and obtain the BP reached 
                    Cnp = intersect(branchPts,neighbour_points(k,:),'stable','rows');

                    if(~isempty(Cnp))
                        neighbour_points(k, :) = [];
                        non_visited_points = [non_visited_points; neighbour_points];
                        non_visited_points(end+1,:) = Cnp;
                        break;
                    end
                end
            end

            % #case when we are ending to branch point
            if ((branch_point_flag & current_strand) == true)
                strand(count_strand,:) = current_point;
                current_strand = false;
                strand_collection{count_strandCollection} = strand(1:count_strand,:);
                count_strand = 1;
                count_strandCollection = count_strandCollection + 1;

                for m = 1: size(neighbour_points,1)
                    ParentPoints{count_parentPoints}{1,1} = neighbour_points(m,:);
                    ParentPoints{count_parentPoints}{2,1} = current_point;
                    count_parentPoints = count_parentPoints + 1;
                end
                non_visited_points = [non_visited_points; neighbour_points];
            end

            %#case when new point is neighbour of branch point
            if (~branch_point_flag && (current_strand == false))
                for n = 1 : size(ParentPoints,2)
%                     size(ParentPoints,2)
%                     ParentPoints{n}{1,1}
                    
% ParentPoints{n}{1,1}
                    if current_point == ParentPoints{n}{1,1}
                        current_strand = true;
                        strand(count_strand,:) = ParentPoints{n}{2,1};
                        count_strand = count_strand + 1;
                        strand(count_strand,:) = current_point;
                        count_strand = count_strand + 1;
                        ParentPoints{n} = [];
                        ParentPoints = ParentPoints(~cellfun('isempty',ParentPoints));
                        count_parentPoints = count_parentPoints - 1;  
                        non_visited_points = [non_visited_points; neighbour_points];
                    end
                end
            end
        end


        if count == 2
            %#case when we are in straight line and not starting 
            if current_strand == true
                strand(count_strand,:) = current_point;
                count_strand = count_strand + 1;
                non_visited_points = [non_visited_points; neighbour_points];

            else
                for m =1:size(ParentPoints,2)
                    if current_point == ParentPoints{m}{1,1}
                        current_strand = true;
                        strand(count_strand,:) = ParentPoints{m}{2,1};
                        count_strand = count_strand + 1;
                        strand(count_strand,:) = current_point;
                        count_strand = count_strand + 1;
                        ParentPoints{m} = [];
                        ParentPoints = ParentPoints(~cellfun('isempty',ParentPoints));
                        count_parentPoints = count_parentPoints - 1;  
                        non_visited_points = [non_visited_points; neighbour_points];
                    end
                end
            end
        end
    end    
end

% Extracts decison matrix to check splitable BPs
decisionMatrix = {};
for m = 1:size(branchPts,1)
    count_connectivity = 1;
    for n = 1:length(strand_collection)
        if (branchPts(m,:) == strand_collection{n}(1,:))
            arcLen = arclength(strand_collection{n}(:,1),strand_collection{n}(:,2),'spline');
            decisionMatrix{m}{count_connectivity,1} = [branchPts(m,:), strand_collection{n}(end,:), arcLen];
            count_connectivity = count_connectivity + 1;
        end
        if (branchPts(m,:) == strand_collection{n}(end,:))
            arcLen = arclength(strand_collection{n}(:,1),strand_collection{n}(:,2),'spline');
            decisionMatrix{m}{count_connectivity,1} = [branchPts(m,:), strand_collection{n}(1,:), arcLen];
            count_connectivity = count_connectivity + 1;
        end
    end
end

% Extract branch points that satisfy the length criterion
splitBPRowCol = [];
cntBP2split = 1;
for m = 1:length(decisionMatrix)
    if(length(decisionMatrix{m}) > 2)
        branchDecision = cell2mat(decisionMatrix{m});
        branchDist = branchDecision(:,5);
        branchDistGreatThresholdNum = find(branchDist > branchlengthThreshold);
        if(length(branchDistGreatThresholdNum) > 2)
            splitBPRowCol(cntBP2split,:) = branchDecision(1,1:2);
            cntBP2split = cntBP2split + 1;
        end
    end
end

% Initialization
branches_Count = zeros(size(splitBPRowCol,1),1);

% Find number of intersections
for i = 1:size(splitBPRowCol,1)
   bpi = splitBPRowCol(i,1);
   bpj = splitBPRowCol(i,2);
   
   W = BW_thin(bpi,bpj-1);
   E = BW_thin(bpi,bpj+1);
   
   N = BW_thin(bpi-1,bpj);
   S = BW_thin(bpi+1,bpj);
   
   NE = BW_thin(bpi-1,bpj+1);
   SE = BW_thin(bpi+1,bpj+1);
   
   NW = BW_thin(bpi-1,bpj-1);
   SW = BW_thin(bpi+1,bpj-1);
   
   branches_Count(i) = N+E+W+S+NE+SE+NW+SW; 
end

% Initializations
searchRadius = 1;
branch_num = length(branches_Count);
storeCircCoords = cell(branch_num,1);
circRadii = zeros(branch_num,1);

for i = 1:branch_num
    
    while (1)
        
        % Bound counter
        boundCounter = 0;
        
        % Get circle coordinates
        [xc, yc] = getmidpointcircle(splitBPRowCol(i,2), splitBPRowCol(i,1), searchRadius);

        % Bound check
        negxc = find(xc <= 0);
        negyc = find(yc <= 0);
        maxcolxc = find(xc > columns);
        maxrocyc = find(yc > rows);
        
        if (numel(negxc) > 1 || numel(negxc) > 1 || numel(maxcolxc) > 1 || numel(maxrocyc) > 1)
            boundCounter = 1;
        end
        
        % Check and replace max/min limits (coordinates)
        xc(xc <= 0)  = 1;
        yc(yc <= 0)  = 1;
        
        xc(xc > columns)= columns;
        yc(yc > rows)   = rows;
        

        % Branch transition points initialize
        branchTransition = 0;
        
        for j = 1:length(xc)-1
            pixelColor_i = BW(yc(j), xc(j));
            pixelColor_j = BW(yc(j+1), xc(j+1));
            if(abs(pixelColor_i - pixelColor_j) ~= 0)
                branchTransition = branchTransition + 1;
            end  
        end
        if(branchTransition >= branches_Count(i) * 2 || boundCounter == 1)
            break;
        end
        searchRadius = searchRadius + 1;
        
    end
    
    % Store circle corodinates and radii
    storeCircCoords{i} = [xc, yc];
    circRadii(i) = searchRadius;
end

% Image of binary circles
circImage = false(rows, columns); 
for i = 1:length(storeCircCoords)
    circCoords = storeCircCoords{i};
    for j = 1:size(circCoords,1)
        circImage(circCoords(j,2),circCoords(j,1)) = true;
    end
end

% Fill the cicles (flood filling)
circImageFilled = imfill(circImage,[splitBPRowCol(:,1), splitBPRowCol(:,2)],4);
branchFill      = bitand(BW,circImageFilled);

% Debranched image
debranchedImage = imsubtract(BW,branchFill);
debranchedImage = logical(debranchedImage);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Show figures
if (strcmp(showFigure,'yes'))
    f1 = figure(1);
    set(f1,'Name','Crack Debranch','NumberTitle','on')
    
    % Original image
    ax1 = subplot(2,4,1); imshow(Igray);
    title('Original image');
    
    % BW image
    ax2 = subplot(2,4,2); imshow(BW);
    title('BW image');
    
    % Overlay image
    rgb = imoverlay(BW, circImageFilled, [0 1 0]);
    ax3 = subplot(2,4,3); imshow(rgb)
    hold on
    for i =1:length(storeCircCoords)
        cricCoord = storeCircCoords{i};
        plot(cricCoord(:,1),cricCoord(:,2),'.r');
    end
    hold off
    title('Overlay image');

    % Branch/end points image
    ax4 = subplot(2,4,4); imshow(BW_thin);
    hold on ; 
    if ~(isempty(branchPts))
        plot(branchPts(:,2),branchPts(:,1),'rx');
        plot(endPts(:,2),endPts(:,1),'*');
        legend('Branch points','End points')
    else
        plot(endPts(:,2),endPts(:,1),'*');
        legend('End points')
    end
    hold off
    title('Branch/end points');
    
    % Branches text
    if ~(isempty(branches_Count))
        textCell = cellstr(string(allBranches_Count));
        RGBtext  = insertText(Igray,[colBP,rowBP],textCell,'FontSize',18,...
                             'TextColor',[0 1 0]);
        ax5 = subplot(2,4,5); imshow(RGBtext);
        title('Branches number');
    else
        ax5 = subplot(2,4,5); imshow([]);
    end
    
    % Branches/end points at traversed branch/end point
    if ~(isempty(splitBPRowCol))
        ax6 = [];
%         BPtextCell = cellstr(join(string([splitBPRowCol(:,2),splitBPRowCol(:,1)]),','));
%         for i = 1:size(traverseEPindx,1)
%             geoDist2Disp(i,1) = round(geoDist(traverseEPindx(i,1), traverseEPindx(i,2)),1);
%         end
%         travEPtextCell = cellstr(string(geoDist2Disp));
%         
%         % Text inputs
%         text2disp = [BPtextCell;travEPtextCell];
%         textPosition = [splitBPRowCol(:,2),splitBPRowCol(:,1); traverseEPindx(:,2), traverseEPindx(:,1)];
%         
%         % Text insertion
%         BPTravPointtext = insertText(Igray,textPosition,text2disp,'FontSize',12,...
%                                  'TextColor',[0 1 0]);
%         ax6 = subplot(2,4,6); imshow(BPTravPointtext);
%         title('BP to EPs Distnace');
    else
        ax6 = subplot(2,4,6); imshow([]);
    end

    ax7 = subplot(2,4,7); imshow(branchFill);
    title('Filled image');
    
    ax8 = subplot(2,4,8); imshow(debranchedImage);
    title('Debranched image');
    
    linkaxes([ax1,ax2,ax3,ax4,ax5,ax6,ax7,ax8],'xy')
end
%}


% Auxillary function
function [neighbourPnts, count] = detect_neighbour_points(BW_thin, current_node, visited_matrix)
    neighbourPnts = [];
    count = 0;
    count2 = 1;
    row = current_node(1);
    col = current_node(2);
    for ii = max(row - 1, 1): min(row + 1, rows)
        for jj = max(col - 1, 1): min(col + 1, columns)
            if (BW_thin(ii,jj) == true && ~ (ii == row && jj == col))
                count = count + 1;
                if (~visited_matrix(ii,jj))
                    neighbourPnts(count2,:) = [ii,jj];
                    count2 = count2 + 1;
                end
            end
        end
    end
end

end

