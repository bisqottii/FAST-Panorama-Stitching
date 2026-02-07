%============================================
% Q1: Load and Resize Images
%============================================

% First set
S1_im1_resized = imresize(im2double(imread('S1-im1.png')), [750 480]);
S1_im2_resized = imresize(im2double(imread('S1-im2.png')), [750 480]);

% Second set
S2_im1_resized = imresize(im2double(imread('S2-im1.png')), [750 480]);
S2_im2_resized = imresize(im2double(imread('S2-im2.png')), [750 480]);

% Third set
S3_im1_resized = imresize(im2double(imread('S3-im1.png')), [750 480]);
S3_im2_resized = imresize(im2double(imread('S3-im2.png')), [750 480]);

% Forth set
S4_im1_resized = imresize(im2double(imread('S4-im1.png')), [750 480]);
S4_im2_resized = imresize(im2double(imread('S4-im2.png')), [750 480]);

%============================================
% Q2: Implement FAST Detector and Visualize
%============================================

function corners = my_fast_detector(imageIn)
    image = im2gray(imageIn);

    I1 = circshift(image, [0 -3]);    % Left 3 pixels
    I5 = circshift(image, [0 3]);     % Right 3 pixels
    I3 = circshift(image, [-3 0]);    % Up 3 pixels
    I7 = circshift(image, [3 0]);     % Down 3 pixels
    
    I2 = circshift(image, [-2 -2]);   % Upper-left
    I4 = circshift(image, [-2 2]);    % Upper-right
    I6 = circshift(image, [2 2]);     % Lower-right
    I8 = circshift(image, [2 -2]);    % Lower-left
    
    I9 = circshift(image, [-1 -3]);   % Left-mid
    I13 = circshift(image, [1 -3]);   % Left-bottom
    I11 = circshift(image, [-1 3]);   % Right-mid
    I15 = circshift(image, [1 3]);    % Right-top
    
    I10 = circshift(image, [-3 -1]);  % Top-left-mid
    I14 = circshift(image, [-3 1]);   % Top-right-mid
    I12 = circshift(image, [3 -1]);   % Bottom-left-mid
    I16 = circshift(image, [3 1]);    % Bottom-right-mid

    threshold = 0.1;

    brighter = (I1 > image + threshold) + (I5 > image + threshold) + ...
               (I3 > image + threshold) + (I7 > image + threshold) + ...
               (I2 > image + threshold) + (I4 > image + threshold) + ...
               (I6 > image + threshold) + (I8 > image + threshold) + ...
               (I9 > image + threshold) + (I13 > image + threshold) + ...
               (I11 > image + threshold) + (I15 > image + threshold) + ...
               (I10 > image + threshold) + (I14 > image + threshold) + ...
               (I12 > image + threshold) + (I16 > image + threshold);
    
    darker = (I1 < image - threshold) + (I5 < image - threshold) + ...
             (I3 < image - threshold) + (I7 < image - threshold) + ...
             (I2 < image - threshold) + (I4 < image - threshold) + ...
             (I6 < image - threshold) + (I8 < image - threshold) + ...
             (I9 < image - threshold) + (I13 < image - threshold) + ...
             (I11 < image - threshold) + (I15 < image - threshold) + ...
             (I10 < image - threshold) + (I14 < image - threshold) + ...
             (I12 < image - threshold) + (I16 < image - threshold);
         
    corner_mask = (brighter >= 9) | (darker >= 9);
    corner_mask(1:3, :) = 0;
    corner_mask(end-2:end, :) = 0;
    corner_mask(:, 1:3) = 0;
    corner_mask(:, end-2:end) = 0;
    
    [y, x] = find(corner_mask);
    corners = [x, y];
end


%============================================
% Q2.1: Implement FASTR 
%============================================

function fastR_points = harris_corners_measure(imageIn, corners)
    image = im2gray(imageIn);

    sobel_x = [-1 0 1; -2 0 2; -1 0 1];
    sobel_y = sobel_x';
    
    I_x = imfilter(image, sobel_x, 'replicate');
    I_y = imfilter(image, sobel_y, 'replicate');
    
    I_xx = I_x .^ 2;
    I_yy = I_y .^ 2;
    I_xy = I_x .* I_y;
    
    sigma = 2.5;
    gauss_filter = fspecial('gaussian', 2 * ceil(3 * sigma) + 1, sigma);
    I_xx = imfilter(I_xx, gauss_filter, 'replicate');
    I_yy = imfilter(I_yy, gauss_filter, 'replicate');
    I_xy = imfilter(I_xy, gauss_filter, 'replicate');
    
    k = 0.04;
    R = (I_xx .* I_yy - I_xy .^ 2) - k * ((I_xx + I_yy) .^ 2);
    
    const_harris_threshold = 0.005;
    R_thresholded = R > const_harris_threshold;
    
    valid_corners = R_thresholded(sub2ind(size(image), corners(:,2), corners(:,1)));
    fastR_points = corners(valid_corners, :);
end


%============================================
% Q2: Visualize & Performance Comparison
%============================================

function plot_and_save_points(image, points, filename)
    % Create a borderless figure
    fig = figure('Color', 'none', 'Units', 'pixels', ...
                 'Position', [100, 100, size(image, 2), size(image, 1)], ...
                 'MenuBar', 'none', 'ToolBar', 'none', ...
                 'Resize', 'off', 'WindowStyle', 'normal');
    
    imshow(image, 'InitialMagnification', 'fit'); 
    hold on;
    plot(points(:,1), points(:,2), 'r.');
    hold off;
    axis off;
    set(gca, 'Color', 'none');
    set(gca, 'Position', [0, 0, 1, 1]);
    saveas(fig, filename);
    close(fig);
end

%================================================================

corners1 = my_fast_detector(S1_im1_resized);
plot_and_save_points(S1_im1_resized, corners1, 'S1-fast.png');

fastR_points1 = harris_corners_measure(S1_im1_resized, corners1);
plot_and_save_points(S1_im1_resized, fastR_points1, 'S1-fastR.png');

%================================================================

corners2 = my_fast_detector(S2_im1_resized);
plot_and_save_points(S2_im1_resized, corners2, 'S2-fast.png');

fastR_points2 = harris_corners_measure(S2_im1_resized, corners2);
plot_and_save_points(S2_im1_resized, fastR_points2, 'S2-fastR.png');

%================================================================

corners2 = my_fast_detector(S3_im1_resized);
plot_and_save_points(S3_im1_resized, corners2, 'S3-fast.png');

fastR_points2 = harris_corners_measure(S3_im1_resized, corners2);
plot_and_save_points(S3_im1_resized, fastR_points2, 'S3-fastR.png');

%================================================================

corners2 = my_fast_detector(S4_im1_resized);
plot_and_save_points(S4_im1_resized, corners2, 'S4-fast.png');

fastR_points2 = harris_corners_measure(S4_im1_resized, corners2);
plot_and_save_points(S4_im1_resized, fastR_points2, 'S5-fastR.png');

%================================================================

num_of_images = 4;

fast_times = zeros(1, num_of_images);
fastR_times = zeros(1, num_of_images);

% Measure time for each image set
for i = 1:num_of_images
    eval(['current_image = S', num2str(i), '_im1_resized;']);
    
    % Time the FAST corner detection
    tic;
    corners = my_fast_detector(current_image);
    fast_times(i) = toc;

    %fprintf('FAST Detection Time for S%d: %.4f seconds\n', i, fast_times(i));

    % Time the Harris corner measurement
    tic;
    fastR_points = harris_corners_measure(current_image, corners);
    fastR_times(i) = toc;

    %fprintf('FASTR Measurement Time for S%d: %.4f seconds\n', i, fastR_times(i));
end

average_fast_time = mean(fast_times);
average_fastR_time = mean(fastR_times);

fprintf('Average FAST Detection Time: %.4f seconds\n', average_fast_time);
fprintf('Average FASTR Measurement Time: %.4f seconds\n', average_fastR_time);
fprintf('Difference Time: %.4f seconds\n', (average_fast_time - average_fastR_time));


%============================================
% Q3: Point description and matching
%============================================

function [matchedFastRPoints1, matchedFastRPoints2] = matchSURFFeatures(image1In, image2In, outputPrefix, shouldSave)
    image1 = im2gray(image1In);
    image2 = im2gray(image2In);

    fastPoints1 = my_fast_detector(image1);
    [fastFeatures1, validFastPoints1] = extractFeatures(image1, fastPoints1);

    fastPoints2 = my_fast_detector(image2);
    [fastFeatures2, validFastPoints2] = extractFeatures(image2, fastPoints2);

    indexPairsFast = matchFeatures(fastFeatures1, fastFeatures2, 'Unique', true);
    matchedFastPoints1 = validFastPoints1(indexPairsFast(:, 1), :);
    matchedFastPoints2 = validFastPoints2(indexPairsFast(:, 2), :);

   if (shouldSave == true)
        % Create a borderless figure for FAST matches
        fig1 = figure('Color', 'none', 'Units', 'pixels', ...
                      'MenuBar', 'none', 'ToolBar', 'none', ...
                      'Resize', 'off', 'WindowStyle', 'normal');

        showMatchedFeatures(image1In, image2In, matchedFastPoints1, matchedFastPoints2, 'montage');
        legend('Matched Points in Image 1', 'Matched Points in Image 2', 'Location', 'best');
        set(fig1, 'Position', [100, 100, size(image1In, 2) + size(image2In, 2), max(size(image1In, 1), size(image2In, 1))]);
        axis off;
        set(gca, 'Color', 'none');
        set(gca, 'Position', [0, 0, 1, 1]);
        saveas(fig1, [outputPrefix '-fastMatch.png']);
        close(fig1);
   end

    %===================================================
    %===================================================

    fastRPoints1 = harris_corners_measure(image1, fastPoints1);
    [fastRFeatures1, validFastRPoints1] = extractFeatures(image1, fastRPoints1);

    fastRPoints2 = harris_corners_measure(image2, fastPoints2);
    [fastRFeatures2, validFastRPoints2] = extractFeatures(image2, fastRPoints2);

    indexPairsFastR = matchFeatures(fastRFeatures1, fastRFeatures2,'Unique', true);
    matchedFastRPoints1 = validFastRPoints1(indexPairsFastR(:, 1), :);
    matchedFastRPoints2 = validFastRPoints2(indexPairsFastR(:, 2), :);

    if (shouldSave == true)
        % Create a borderless figure for FASTR matches
        fig2 = figure('Color', 'none', 'Units', 'pixels', ...
                      'MenuBar', 'none', 'ToolBar', 'none', ...
                      'Resize', 'off', 'WindowStyle', 'normal');

        showMatchedFeatures(image1In, image2In, matchedFastRPoints1, matchedFastRPoints2, 'montage');
        legend('Matched Points in Image 1', 'Matched Points in Image 2', 'Location', 'best');
        set(fig2, 'Position', [100, 100, size(image1In, 2) + size(image2In, 2), max(size(image1In, 1), size(image2In, 1))]);
        axis off; 
        set(gca, 'Color', 'none');
        set(gca, 'Position', [0, 0, 1, 1]);
        saveas(fig2, [outputPrefix '-fastRMatch.png']);
        close(fig2);
    end
end


matchSURFFeatures(S1_im1_resized, S1_im2_resized, 'S1', true);
matchSURFFeatures(S2_im1_resized, S2_im2_resized, 'S2', true);
matchSURFFeatures(S3_im1_resized, S3_im2_resized, 'S3', true);
matchSURFFeatures(S4_im1_resized, S4_im2_resized, 'S4', true);

%============================================
% Q4: RANSAC and Panoramas
%============================================

% Got this from the RANSAC lecture video
% Made it into a function to automate Q4 and Q5 by taking in (N) images
% https://www.mathworks.com/help/vision/ug/feature-based-panoramic-image-stitching.html

function makePanorama(outputPrefix, images)
    numImages = length(images);
    tforms(numImages) = projtform2d;
    imageSize = zeros(numImages, 2);
    
    % Compute the homography using RANSAC
    p = 0.99;   % Desired probability
    e = 0.781;  % Estimated proportion of outliers
    s = 4;      % Number of points needed for homography
    maxNumTrials = ceil(log(1 - p) / log(1 - (1 - e)^s));
    maxDistance = 99.9;
    
    for n = 2:numImages
        img1_gray = im2gray(images{n-1});
        img2_gray = im2gray(images{n});
        
        [matchedFastRPoints1, matchedFastRPoints2] = matchSURFFeatures(img1_gray, img2_gray, '', false);
        
        imageSize(n, :) = size(images{n}, 1:2);
    
        tforms(n) = estgeotform2d(matchedFastRPoints2, matchedFastRPoints1, ...
                                   'projective', 'Confidence', maxDistance, 'MaxNumTrials', maxNumTrials);
    
        tforms(n).A = tforms(n-1).A * tforms(n).A; 
    end
    
    for idx = 1:numel(tforms)           
        [xlim(idx,:), ylim(idx,:)] = outputLimits(tforms(idx), [1 imageSize(idx, 2)], [1 imageSize(idx, 1)]);    
    end 

    avgXLim = mean(xlim, 2);
    [~, idx] = sort(avgXLim);
    centerIdx = floor((numel(tforms) + 1) / 2);
    centerImageIdx = idx(centerIdx);
    
    Tinv = invert(tforms(centerImageIdx));
    for idx = 1:numel(tforms)    
        tforms(idx).A = Tinv.A * tforms(idx).A;
    end

    for idx = 1:numel(tforms)           
        [xlim(idx,:), ylim(idx,:)] = outputLimits(tforms(idx), [1 imageSize(idx, 2)], [1 imageSize(idx, 1)]);    
    end 
    
    maxImageSize = max(imageSize);
    xMin = min([1; xlim(:)]);
    xMax = max([maxImageSize(2); xlim(:)]);
    yMin = min([1; ylim(:)]);
    yMax = max([maxImageSize(1); ylim(:)]);
    
    width = round(xMax - xMin);
    height = round(yMax - yMin);
    
    panorama = zeros([height width 3], 'like', images{1});
    
    xLimits = [xMin xMax];
    yLimits = [yMin yMax];
    panoramaView = imref2d([height width], xLimits, yLimits);
    
    for idx = 1:numImages
        I = images{idx};   
        warpedImage = imwarp(I, tforms(idx), 'OutputView', panoramaView);                 
        mask = imwarp(true(size(I, 1), size(I, 2)), tforms(idx), 'OutputView', panoramaView);

        panorama = imblend(warpedImage, panorama, mask, 'ForegroundOpacity', 1);
    end
    
    imwrite(panorama, [outputPrefix '-panorama.png']);
end

images = {S1_im1_resized, S1_im2_resized};
makePanorama('S1', images);

images = {S2_im1_resized, S2_im2_resized};
makePanorama('S2', images);

images = {S3_im1_resized, S3_im2_resized};
makePanorama('S3', images);

images = {S4_im1_resized, S4_im2_resized};
makePanorama('S4', images);

%============================================
% Q5: Stitch 4 images instead of 2
%============================================

images = {S3_im1_resized, S3_im2_resized, S4_im1_resized, S4_im2_resized};
makePanorama('S3-S4', images);