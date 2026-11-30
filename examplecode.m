clear all
load('./data/ImgF_sample.mat')
%%

downsamplesize = 2;

load('./data/sampleMask.mat');
maskOG = Mask; clear Mask
maskOG = maskOG/max(max(maskOG));

%calcium data has been downsampled to [128 128] to accomodate file size
%limits. Need to downsample mask.
mask= spatialBlockDownsample(single(maskOG),downsamplesize, maskOG);
mask(mask~=0) = 1;
sz = size(maskOG) / downsamplesize;
validPixels = find(mask == 1);

num_pix = length(validPixels);

threshold = 1;
ImgF2 = imgf > threshold;

%% the radius was determined from the partial correlation function decay as a function of distance amongst pixels
radius = 16/downsamplesize;

%get the network
[~,network] = distance_network(sz(1),validPixels, radius);

%%

%extract all non-masked segments of recording (e.g., due to motion artifacts).
segments = get_non_zerosegments(ImgF2);

%% extract avalanches, storing their initiation and termination points in all_clusters
% avalanches cannot extend beyond empty frames, to reduce searches we loop
% over all non-zero segments. 


SE = get_strel_dist(radius);
all_clusters = [];
next_id_offset = 0;
for s = 1:length(segments)
    % 1) dilate each frame

    seg = ImgF2(:,segments{s});
    seg = embeddIntoFOV(seg, validPixels, sz);

    f = imdilate(seg, strel('disk', radius));
    f = f.*mask;


    % 2) label clusters
    CC = bwconncomp(f, 6);
    labels3D = labelmatrix(CC);     % H×W×T of cluster IDs
    labeled = single(labels3D).*single(seg); %remove the dilation
    labeled = reshape(labeled, prod(sz), length(segments{s}));
    labeled = labeled(validPixels, :); %labeled now contains the integer labels of each cluster

    clusters = getClusterStats(labeled, network);
    
    % start_times and ids have to be updated to
    % ensure non-collisions across non-zero segments.
    for i = 1:numel(clusters)
        clusters(i).id = clusters(i).id + next_id_offset;
        clusters(i).start_time = clusters(i).start_time + segments{s}(1);
    end

    all_clusters = [all_clusters, clusters];
    next_id_offset = max([all_clusters.id]);
end

clear s next_id_offset CC SE clusters f
clear labeled labels3d

%% Plot avalanche statistics
%panel 1: avalanche sizes for all avalanches
%panel 2: avalanche sizes for singleroot/mergeless avalanches
%panel 3: avalanche sizes for multiroot/merged avalanches


S = [all_clusters.size];
D = [all_clusters.duration];
M = [all_clusters.merge_flag];

S_mergeless = S(M == 0);
D_mergeless = D(M == 0);

S_merged = S(M == 1);
D_merged = D(M == 1);

clf
X = {S, S_mergeless, S_merged};
exponent = [1.25, 1.5, 1.];
titles = {'All', 'Mergeless', 'Merged'};

bin_param = 1.6; %typically between 1 and 2. 

for i = 1:3
    subplot(1,3,i)
    [md, fq] = kimlnbin(X{i},bin_param);
    loglog(md, fq)
    hold on

    %plot the reference line
    loglog(md, 1*md.^-exponent(i), '--k', 'DisplayName', ['\tau = ' num2str(exponent(i))])

    title(titles{i})
    xticks(10.^[0:6])

if i == 1
ylabel('p(S)')
end

if i == 2
xlabel('Avalanche Size, S')
end
legend(legendUnq())
set(gca,'fontsize', 13)
end




%% Example: plot avalanche initiation map
%plot how many times a pixel was classified as having been a root for an
%avalanche (across all avalanches)

density = zeros(sz);
for i =1:length(all_clusters)
    frame = zeros(1, num_pix);
    frame([all_clusters(i).roots]) = 1;
    frame = embeddIntoFOV(frame', validPixels, sz);
    density = density + frame;
end

density = density / length(all_clusters);

imagesc(density, 'AlphaData', mask)
set(gca,'color', 'k')
xticks([])
yticks([])
title('Root Density')
clim([0 0.01])
colorbar()







function segments = get_non_zerosegments(ImgF)
%segment the recording into chunks of non-zero activity;
trace = sum(ImgF);
nanidx = find(isfinite(trace) == 0);
trace(nanidx) = 0;
[~,segments] = segmentSeries(trace);
segments = {segments{2:2:end}};

end




