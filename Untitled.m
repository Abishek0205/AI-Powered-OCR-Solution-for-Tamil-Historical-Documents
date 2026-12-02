clc; clear; close all;

%% Step 1: Generate Random Tamil Character Dataset
numSamples = 50;  % Number of character images to generate
imageSize = [50 50]; % Standard size for each character
tamilChars = {'அ', 'ஆ', 'இ', 'ஈ', 'உ', 'ஊ', 'எ', 'ஏ', 'ஐ', 'ஒ'}; % Sample Tamil characters
numClasses = numel(tamilChars);
labels = repelem(1:numClasses, numSamples / numClasses)'; % Assign class labels

featureMatrix = []; % Store extracted features
characterLabels = tamilChars; % Store Tamil characters

for i = 1:numSamples
    % Create a random binary image to simulate a Tamil character
    charImg = imresize(imbinarize(rand(imageSize)), imageSize);
    
    % Feature Extraction (Simple Example: Histogram Features)
    features = sum(charImg, 1); % Sum along columns
    featureMatrix = [featureMatrix; features]; % Append features
    
    % Display (Optional)
    figure(1); imshow(charImg); title(['Character: ', tamilChars{mod(i-1, numClasses) + 1}]);

end

%% Step 2: Train Multi-Class XGBoost Model
xgboostModel = fitcensemble(featureMatrix, labels, 'Method', 'AdaBoostM2', 'Learners', 'Tree');

%% Step 3: Save Model & Labels
save('xgboost_model.mat', 'xgboostModel');
save('class_labels.mat', 'characterLabels');

disp('XGBoost model and character labels saved successfully!');
