function make_sample_from_ds004504(dsRoot, outRoot, nPerGroup, maxSeconds)
%MAKE_SAMPLE_FROM_DS004504 Convert OpenNeuro ds004504 records to EEG-S-Proc input.
%
%   make_sample_from_ds004504(dsRoot)
%   make_sample_from_ds004504(dsRoot, outRoot, nPerGroup, maxSeconds)
%
%   dsRoot      folder of the downloaded OpenNeuro dataset ds004504
%               ("A dataset of EEG recordings from: Alzheimer's disease,
%               Frontotemporal dementia and Healthy subjects", CC0 license)
%   outRoot     output folder (default: data/sample next to this repository)
%   nPerGroup   subjects per group (default 3); the app needs the same
%               number of subjects in every group
%   maxSeconds  seconds kept from the start of each record (default 300)
%
%   Writes outRoot/AD/AD_NN.mat (Alzheimer's disease, group "A" in the
%   dataset) and outRoot/C/C_NN.mat (healthy controls, group "C"). The
%   frontotemporal dementia group ("F") is not used.
%
%   The dataset is recorded against a common reference with 19 electrodes.
%   EEG-S-Proc selects scalp regions by channel number and expects the
%   16-channel longitudinal bipolar montage of its original data, so this
%   function builds that montage (Fp1-F7 ... T6-O2, in the same order) and
%   adds Cz-Pz as channel 17. Values are in microvolts.
%
%   Each output file holds the struct "nkdata" that the app reads.

    here = fileparts(mfilename('fullpath'));
    if nargin < 2 || isempty(outRoot),    outRoot = fullfile(here, '..', 'data', 'sample'); end
    if nargin < 3 || isempty(nPerGroup),  nPerGroup = 3; end
    if nargin < 4 || isempty(maxSeconds), maxSeconds = 300; end

    % Bipolar pairs in the order EEG-S-Proc expects (channels 1-16), then channel 17
    pairs = {'Fp1','F7'; 'F7','T3'; 'T3','T5'; 'T5','O1'; ...
             'Fp1','F3'; 'F3','C3'; 'C3','P3'; 'P3','O1'; ...
             'Fp2','F4'; 'F4','C4'; 'C4','P4'; 'P4','O2'; ...
             'Fp2','F8'; 'F8','T4'; 'T4','T6'; 'T6','O2'; ...
             'Cz','Pz'};

    groups = struct('code', {'A', 'C'}, 'folder', {'AD', 'C'});

    tsv = fullfile(dsRoot, 'participants.tsv');
    if ~exist(tsv, 'file')
        error('participants.tsv not found in %s. Is this the ds004504 folder?', dsRoot);
    end
    T = readtable(tsv, 'FileType', 'text', 'Delimiter', '\t');

    for g = 1:numel(groups)
        ids = T.participant_id(strcmp(T.Group, groups(g).code));
        if numel(ids) < nPerGroup
            error('Group %s has only %d subjects.', groups(g).code, numel(ids));
        end
        outDir = fullfile(outRoot, groups(g).folder);
        if ~exist(outDir, 'dir'), mkdir(outDir); end

        for s = 1:nPerGroup
            setFile = dir(fullfile(dsRoot, ids{s}, 'eeg', '*_eeg.set'));
            if isempty(setFile)
                error('No .set file for %s. Download the full dataset, not only metadata.', ids{s});
            end
            [x, labels, fs] = read_eeglab_set(fullfile(setFile(1).folder, setFile(1).name));

            n = min(size(x, 2), round(maxSeconds * fs));
            eeg = zeros(size(pairs, 1), n);
            names = cell(size(pairs, 1), 1);
            for p = 1:size(pairs, 1)
                a = find_channel(labels, pairs{p, 1});
                b = find_channel(labels, pairs{p, 2});
                eeg(p, :) = x(a, 1:n) - x(b, 1:n);
                names{p} = [pairs{p, 1} '-' pairs{p, 2}];
            end

            nkdata = struct();
            nkdata.eeg = eeg;
            nkdata.multiplier = 1;
            nkdata.num_dpoints = n;
            nkdata.nchannels = size(eeg, 1);
            nkdata.bsweep = 0;
            nkdata.ms_per_sample = 1000 / fs;
            nkdata.binsuV = 1;
            nkdata.start_time = '';
            nkdata.sampHz = fs;
            nkdata.ch_names = char(names);
            nkdata.source = sprintf('OpenNeuro ds004504, %s (CC0)', ids{s});

            outFile = fullfile(outDir, sprintf('%s_%02d.mat', groups(g).folder, s));
            save(outFile, 'nkdata');
            fprintf('%s -> %s (%.0f s)\n', ids{s}, outFile, n / fs);
        end
    end
end

function [x, labels, fs] = read_eeglab_set(file)
% Read an EEGLAB .set file (and its .fdt data file, if any) without EEGLAB.
    S = load(file, '-mat');
    if isfield(S, 'EEG'), EEG = S.EEG; else, EEG = S; end
    fs = double(EEG.srate);
    labels = {EEG.chanlocs.labels};
    if ischar(EEG.data)
        fid = fopen(fullfile(fileparts(file), EEG.data), 'r', 'ieee-le');
        if fid < 0, error('Cannot open data file %s', EEG.data); end
        x = fread(fid, [double(EEG.nbchan), double(EEG.pnts) * double(EEG.trials)], 'float32');
        fclose(fid);
    else
        x = double(EEG.data);
    end
end

function idx = find_channel(labels, name)
% Find a channel by name; accepts the newer 10-10 names for T3/T4/T5/T6.
    alias = struct('T3', 'T7', 'T4', 'T8', 'T5', 'P7', 'T6', 'P8');
    idx = find(strcmpi(strtrim(labels), name), 1);
    if isempty(idx) && isfield(alias, name)
        idx = find(strcmpi(strtrim(labels), alias.(name)), 1);
    end
    if isempty(idx)
        error('Channel %s not found. Channels in file: %s', name, strjoin(labels, ', '));
    end
end
