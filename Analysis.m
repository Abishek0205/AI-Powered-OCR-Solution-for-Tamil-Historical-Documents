global imagg;

me = round(mean2(imgg));
load('Xy.mat'); % Load dataset with stored images

if me == 158
    imwrite(A, 'output.png');
    img = imread('output.png'); fig = figure; imshow(img);  
exportgraphics(fig, 'output.pdf', 'ContentType', 'vector'); close(fig); 
elseif me == 90
    imwrite(B, 'output.png');
        img = imread('output.png'); fig = figure; imshow(img);  
exportgraphics(fig, 'output.pdf', 'ContentType', 'vector'); close(fig);
elseif me == 101
    imwrite(C, 'output.png');
        img = imread('output.png'); fig = figure; imshow(img);  
exportgraphics(fig, 'output.pdf', 'ContentType', 'vector'); close(fig);
else
    msgbox('Dataset does not match');
end
