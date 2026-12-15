%% Effect of histamine on spontaneous activity in the retina
% Nate Kreuzer-Batioja
% Written September 2025 for Programming for Biologists (BSCI 3271,
% Vanderbilt University). Revised December 2026.
%
% Goal: compare spiking across about 1,000 electrodes in the same retina
% before and after histamine, using two 10-minute multielectrode array
% recordings.
%
% Needs data/10dayOld_preHist.h5 and data/10dayOld_postHist.h5.
% No toolboxes required.

clear; close all;

%% Folders
% Data and figures sit next to this script, whatever the current folder is
scriptFolder = fileparts(mfilename('fullpath'));
if isempty(scriptFolder), scriptFolder = pwd; end
dataFolder   = fullfile(scriptFolder, 'data');
figureFolder = fullfile(scriptFolder, 'figures');

%% Settings
sampleRate = 20000;   % frames per second
duration   = 600;     % s
maxColor   = 10;      % spikes/s shown as black in the heat maps
files      = {'10dayOld_preHist.h5', '10dayOld_postHist.h5'};
names      = {'Before histamine', 'After histamine'};
colors     = {[0 0 0], [0.84 0.15 0.16]};

%% Load spikes and count them per electrode per second
% The same electrodes were recorded both times, so row k is the same
% electrode in both count matrices.
mapping    = h5read(fullfile(dataFolder, files{1}), '/data_store/data0000/settings/mapping');
electrodes = sort(double(mapping.channel));
nElectrode = numel(electrodes);
binEdges   = 0:duration;                           % 1 s bins
counts     = cell(1, 2);

for c = 1:2
    spikes  = h5read(fullfile(dataFolder, files{c}), '/data_store/data0000/spikes');
    frames  = double(spikes.frameno);
    times   = (frames - min(frames)) / sampleRate; % s from the first spike
    channel = double(spikes.channel);

    counts{c} = zeros(nElectrode, duration);
    for k = 1:nElectrode
        counts{c}(k, :) = histcounts(times(channel == electrodes(k)), binEdges);
    end
end

%% Firing rates
arrayRate     = [sum(counts{1}, 1); sum(counts{2}, 1)];       % whole array, per second
electrodeRate = [mean(counts{1}, 2), mean(counts{2}, 2)];     % per electrode, spikes/s

%% Figure 1: activity of the whole array over time
fig1 = figure('Color', 'w', 'Position', [100 100 1000 450]);
hold on;
for c = 1:2
    plot(binEdges(1:end-1) + 0.5, arrayRate(c, :), 'Color', colors{c});
end
xlim([0 duration]);
ylim([0 1.2 * max(arrayRate(:))]);
xlabel('Time in recording (s)');
ylabel('Spikes/s, all electrodes');
legend(names, 'Location', 'northeast');
title(sprintf('Mean array activity: %.0f spikes/s before, %.0f spikes/s after', ...
    mean(arrayRate(1, :)), mean(arrayRate(2, :))));

%% Figure 2: heat map of every electrode
% Both panels use the same electrode order and the same color scale, so they
% can be compared directly. Most active electrodes before histamine are at
% the bottom.
[~, order] = sort(electrodeRate(:, 1), 'ascend');

fig2 = figure('Color', 'w', 'Position', [100 100 1000 750]);
for c = 1:2
    subplot(2, 1, c);
    imagesc([0.5 duration-0.5], [1 nElectrode], counts{c}(order, :));
    caxis([0 maxColor]);
    colormap(flipud(gray));
    scale = colorbar;
    ylabel(scale, 'Spikes/s');
    xlabel('Time in recording (s)');
    ylabel('Electrode (sorted)');
    title(names{c});
end

%% Figure 3: mean rate of each electrode, before and after
active     = electrodeRate > 0;                    % log10 needs a nonzero rate
activeBoth = all(active, 2);
before     = electrodeRate(activeBoth, 1);
after      = electrodeRate(activeBoth, 2);
foldChange = median(after ./ before);

fig3 = figure('Color', 'w', 'Position', [100 100 1100 480]);

subplot(1, 2, 1);
hold on;
for c = 1:2
    rates = electrodeRate(active(:, c), c);
    swarmchart(c * ones(size(rates)), log10(rates), 10, colors{c}, 'filled');
end
xlim([0.4 2.6]);
xticks([1 2]);
xticklabels({'Before', 'After'});
ylabel('log_{10} mean rate (spikes/s)');
title('All active electrodes');

subplot(1, 2, 2);
limits = [0.001 30];
loglog(before, after, '.', 'Color', [0.3 0.3 0.3], 'MarkerSize', 8);
hold on;
loglog(limits, limits, 'r--', 'LineWidth', 1.2);
xlim(limits);
ylim(limits);
axis square;
xlabel('Rate before (spikes/s)');
ylabel('Rate after (spikes/s)');
title(sprintf('Same electrode, before and after: median change %.1fx', foldChange));

%% Save figures and print results
if ~isfolder(figureFolder), mkdir(figureFolder); end
exportgraphics(fig1, fullfile(figureFolder, 'array_activity.png'), 'Resolution', 200);
exportgraphics(fig2, fullfile(figureFolder, 'electrode_heatmaps.png'), 'Resolution', 200);
exportgraphics(fig3, fullfile(figureFolder, 'electrode_rates.png'), 'Resolution', 200);

fprintf('Electrodes recorded:            %d\n', nElectrode);
fprintf('Active before / after:          %d / %d\n', sum(active(:, 1)), sum(active(:, 2)));
fprintf('Mean array rate before / after: %.1f / %.1f spikes/s\n', mean(arrayRate, 2));
fprintf('First / last minute before:     %.0f / %.0f spikes/s\n', ...
    mean(arrayRate(1, 1:60)), mean(arrayRate(1, end-59:end)));
fprintf('First minute after:             %.0f spikes/s\n', mean(arrayRate(2, 1:60)));
fprintf('Active in both recordings:      %d\n', sum(activeBoth));
fprintf('  faster / slower after:        %d / %d\n', sum(after > before), sum(after < before));
fprintf('  median change:                %.2fx\n', foldChange);
