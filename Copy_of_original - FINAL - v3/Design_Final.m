function varargout = Design_Final(varargin)
% DESIGN_FINAL MATLAB code for Design_Final.fig
%      DESIGN_FINAL, by itself, creates a new DESIGN_FINAL or raises the existing
%      singleton*.
%
%      H = DESIGN_FINAL returns the handle to a new DESIGN_FINAL or the handle to
%      the existing singleton*.
%
%      DESIGN_FINAL('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in DESIGN_FINAL.M with the given input arguments.
%
%      DESIGN_FINAL('Property','Value',...) creates a new DESIGN_FINAL or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before Design_Final_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to Design_Final_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help Design_Final

% Last Modified by GUIDE v2.5 23-Feb-2025 08:52:05

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @Design_Final_OpeningFcn, ...
                   'gui_OutputFcn',  @Design_Final_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before Design_Final is made visible.
function Design_Final_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to Design_Final (see VARARGIN)

% Choose default command line output for Design_Final
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes Design_Final wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = Design_Final_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in pushbutton1.
function pushbutton1_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
 global imagg;
 
%% Step 1: Select and Preprocess Image
[filename, pathname] = uigetfile({'*.*';'*.jpg';'*.jpeg';'*.png'}, 'Select Image File');
if isequal(filename,0)
    disp('No file selected.');
    return;
end
I = fullfile(pathname, filename); % Get full file path
img = imread(I);  
imgg=img;
imshow(img);


if size(img, 3) == 3
    img = rgb2gray(img);
end


graythresh1 = graythresh(img);
binaryImage = ~imbinarize(img, graythresh1);
binaryImage = bwareaopen(binaryImage, 50); 

%
imageEdge = edge(binaryImage, 'Canny');
se = strel('square', 3);
dilatedImage = imdilate(imageEdge, se);
imageFill = imfill(dilatedImage, 'holes');
imageFill = imageFill & binaryImage;

%% Step 2: Segment Characters
lower = imageFill;
featureMatrix = []; % Store features for classification

while 1
    [upper, lower] = line_separator(lower);
    if isempty(upper)
        break;
    end
    [labeled, numComponents] = bwlabel(upper);   

    for n = 1:numComponents
        [row, column] = find(labeled == n);
        charSegment = upper(min(row):max(row), min(column):max(column));
        
        % Normalize character to fixed size
        BW2 = bwmorph(charSegment, 'thin', 0);
        BW2 = imresize(BW2, [50 50]);

        % Feature Extraction - Ensure exactly 50 features
        extractedFeatures = extractHOGFeatures(BW2, 'CellSize', [5 5]); % Fix HOG features
        extractedFeatures = extractedFeatures(1:50); % Trim to 50 features
        
        featureMatrix = [featureMatrix; extractedFeatures]; % Append features
        
        figure(1); imshow(~BW2);
        pause(0.3);
    end
    
    if isempty(lower)
        break;
    end
end

%% Step 3: Load XGBoost Model and Predict
load('xgboost_model.mat', 'xgboostModel'); 
predictions = predict(xgboostModel, featureMatrix);
load('class_labels.mat', 'characterLabels'); 
predictedText = characterLabels(predictions);
run('Analysis.p');

% --- Executes on button press in pushbutton2.
function pushbutton2_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
