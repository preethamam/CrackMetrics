function [MFAT_ANN, MFAT_KNN, MFAT_SVM] = mfat(input, MFAToptions, num_iter,delta_t,kappa,option, ...
                                               Igray, MdlKNN, ScoreCSVMModel, net)

% Anisotropic diffusion
Im_ad = anisodiff2D(Igray,num_iter,delta_t,kappa,option);
                                           
% Proposed Method (probability based version)
ImFAT = probabiliticMFATSigmas(Im_ad, MFAToptions);
ImFAT = normalize(ImFAT);
BWFAT = logical(ImFAT);

% Binary output
[MFAT_ANN, MFAT_KNN, MFAT_SVM] ...
                    = realCracksClassifierOutputPaper (input, Igray, BWFAT, MdlKNN, ScoreCSVMModel, net);
end

