function [Result_BW_image_ANN,Result_BW_image_KNN,Result_BW_image_SVM,BW_image] ...
    = classifierOutput (input,Igray,BWfiltered,BW,branchFilledImage,showFigure,MdlKNN, MdlSVM, net)

    %----------------------------------------------------------
    % Image parameters
    %----------------------------------------------------------
    % Read image
    [imheight, imwidth, imbytesppix] = size(BW);
                                    
    % Block in rows
    % Most will be blockSizeR but there may be a remainder amount of less than that.
    wholeBlockRows = floor(imheight / input.blockSizeR);
    blockVectorR = [input.blockSizeR * ones(1, wholeBlockRows), rem(imheight, input.blockSizeR)];

    % Block in columns
    wholeBlockCols = floor(imwidth / input.blockSizeC);
    blockVectorC = [input.blockSizeC * ones(1, wholeBlockCols), rem(imwidth, input.blockSizeC)];

    % Create the cell array, ca. 
    % Each cell (except for the remainder cells at the end of the image)
    % in the array contains a blockSizeR by blockSizeC by 3 color array.
    % This line is where the image is actually divided up into blocks.
    blockIMBW  = mat2cell(BW, blockVectorR, blockVectorC);

    % Total blocks in row anc columns
    numPlotsR = size(blockIMBW, 1);
    numPlotsC = size(blockIMBW, 2);

    % Store blocks for Aniso 1 and 2, ANN, KNN, and SVM
    Result_BW_image_ANN = cell(numPlotsR, numPlotsC);
    Result_BW_image_KNN = cell(numPlotsR, numPlotsC);
    Result_BW_image_SVM = cell(numPlotsR, numPlotsC);
    BW_image            = cell(numPlotsR, numPlotsC);
    BW_image_classifier_bypass = cell(numPlotsR, numPlotsC);
    
    for r = 1 : numPlotsR
        for c = 1 : numPlotsC
            
            % Block image
            blockImage = cell2mat(blockIMBW(r,c));
            BW3 = blockImage;
%             figure(3);imshow(BW3)

            %----------------------------------------------------------
            % Feature vector 
            %----------------------------------------------------------
            [Featuremat, Label_matrix, Pixcoords, CircIndex,Branch_points,holes]...
            = crackNonCrackFeaturesLabels2018Revised5JahanFeatures ...
            ([], ...
            blockImage, BW3, [], [],input);

            %----------------------------------------------------------
            % Test feature matrix
            %----------------------------------------------------------
            if (isempty(Featuremat))
                yANN = [];

                yKNN = [];

                ySVM = [];
            else
                % Test feature matrix with ANN
                yANN  = sim (net, Featuremat'); %, 'useParallel','yes');
                yANN  = vec2ind(yANN);

                % Test feature matrix with KNN
                [yKNN,~,~] = predict(MdlKNN, Featuremat);

                % Test feature matrix with SVM
                [ySVM,~,~] = predict(MdlSVM, Featuremat);
            end
            
            %----------------------------------------------------------
            % Fix class 2 in figure BW3
            %----------------------------------------------------------            
            [fixedIMANN, ~, ~, ~] = fixClass2Labels(input, BW3, yANN, Pixcoords,...
                                                    CircIndex,Branch_points,holes, [], []);
            Result_BW_image_ANN(r,c) = {fixedIMANN};

            fixedIMKNN = fixClass2Labels(input, BW3, yKNN, Pixcoords, CircIndex,Branch_points,holes, [], []);
            Result_BW_image_KNN(r,c) = {fixedIMKNN};

            fixedIMSVM = fixClass2Labels(input, BW3, ySVM, Pixcoords, CircIndex,Branch_points,holes, [], []);
            Result_BW_image_SVM(r,c) = {fixedIMSVM};

            fixedIMclassifier_bypass = fixClass2Labels(input, BW3, ySVM, Pixcoords, CircIndex,Branch_points,holes, [], []);
            BW_image_classifier_bypass(r,c) = {fixedIMclassifier_bypass}; 

            BW_image(r,c) = {BW3};
        end
    end

% Convert cell to matrix
Result_BW_image_ANN = cell2mat(Result_BW_image_ANN);
Result_BW_image_KNN = cell2mat(Result_BW_image_KNN);
Result_BW_image_SVM = cell2mat(Result_BW_image_SVM);
BW_image            = cell2mat(BW_image); 

% Combine classifier output with branch filled image
if ~(isempty(branchFilledImage))
    ANNimFinal = imadd(Result_BW_image_ANN,branchFilledImage);
    KNNimFinal = imadd(Result_BW_image_KNN,branchFilledImage);
    SVMimFinal = imadd(Result_BW_image_SVM,branchFilledImage);
else
    ANNimFinal = Result_BW_image_ANN;
    KNNimFinal = Result_BW_image_KNN;
    SVMimFinal = Result_BW_image_SVM;
end

% Show figures
if (strcmp(showFigure,'yes'))
    f1 = figure(2);
    set(f1,'Name','Crack Debranch','NumberTitle','on')
    
    % Original image
    ax1 = subplot(2,3,1); imshow(Igray);
    title('Original image');
    
    % BW image
    ax2 = subplot(2,3,2); imshow(BWfiltered);
    title('BW image');
    
    % Debranched image
    ax3 = subplot(2,3,3); imshow(BW);
    title('Debranched image');
    
    % ANN overlay image
    rgbANN = imoverlay(Igray, ANNimFinal, [1 0 0]);
    ax4 = subplot(2,3,4); imshow(rgbANN);
    title('ANN image');
    
    % KNN overlay image
    rgbKNN = imoverlay(Igray, KNNimFinal, [1 0 0]);
    ax5 = subplot(2,3,5); imshow(rgbKNN);
    title('KNN image');
    
    % SVM overlay image
    rgbSVM = imoverlay(Igray, SVMimFinal, [1 0 0]);
    ax6 = subplot(2,3,6); imshow(rgbSVM);
    title('SVM image');
    
    linkaxes([ax1,ax2,ax3,ax4,ax5,ax6],'xy')
    
    imwrite(rgbANN,'ann.png')
end



end
