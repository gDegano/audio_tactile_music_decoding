clc
clear

% GD_AT_EEG_ICA  ICA-based artefact removal (interactive).

%% ---- CONFIGURATION (edit for your environment) ----
subj      = 5;    % subject number
code_path = 'C:\GXD606\My GitHub\Data-Analysis-Project-2\EEG code\My Functions'; % custom functions
ft_path   = 'C:\GXD606\';  % folder containing fieldtrip
data_root = 'Z:/noppeneu-cortical-track-sleep/AT music/EEG/';  % preprocessed data root

addpath(fullfile(code_path))
addpath(fullfile(ft_path,'fieldtrip'))

sjsstr = {'1','2','3','4','5','6','7','8','9','10','11','12'};

%% ------------------------------
% ---------- SETTINGS -----------
% -------------------------------

% Fs music
Fs_music=44100;
% Runs
num_runs=16;
%orthogonalize
flag_chan=1;


%% LOADING...

% LOADING DATA ...

% LOADING DATA ...
folderO=data_root;
folder=[folderO,'S',num2str(subj),'/'];
folder2=[folderO,'IDX/Wake/Index melodies/'];
load([folder,'Raw/Session 1/data.mat']);
Dall{1,1}=data;
load([folder,'Raw/Session 2/data.mat']);
Dall{2,1}=data;

data = ft_appenddata([], Dall{:});

cfg = [];
cfg.viewmode   = 'vertical';
cfg.continuous = 'no';
cfg.channel    = 'all';
ft_databrowser(cfg, data);


cnt=1;
clear channel
for i=1:2
    if ~(length(data.cfg.previous{1, i}.previous)==1)
        for j=1:length(data.cfg.previous{1, i}.previous)
            if isfield(data.cfg.previous{1, i}.previous{1, j}.previous.previous,'missingchannel')
                if ~isempty(data.cfg.previous{1, i}.previous{1, j}.previous.previous.missingchannel)
                    for k=1:length(data.cfg.previous{1, i}.previous{1, j}.previous.previous.missingchannel)
                        channel{cnt}=['-',data.cfg.previous{1, i}.previous{1, j}.previous.previous.missingchannel{k}];
                        cnt=cnt+1;
                    end
                end
            end
        end
    end
end

if ~isempty(channel) 

% Running ICA
    cfg            = [];
    cfg.method     = 'runica';
    cfg.channel    = {'all', channel{:}};
    cfg.runica.maxsteps = 100;
    comp           = ft_componentanalysis(cfg, data);
    
else
    
    % Running ICA
    cfg            = [];
    cfg.method     = 'runica';
    cfg.runica.maxsteps = 100;
    comp           = ft_componentanalysis(cfg, data);
    
end

cfg          = [];
cfg.channel  = 1:10; % components to be plotted
cfg.viewmode = 'component';
cfg.layout   = 'elec1010.lay'; % specify the layout file that should be used for plotting
ft_databrowser(cfg, comp)


% Cleaned data
cfg               = [];
cfg.component     = [1:7];
data_clean_ica    = ft_rejectcomponent(cfg, comp, data);

cfg = [];
cfg.viewmode   = 'vertical';
cfg.continuous = 'no';
cfg.channel    = 'all';
ft_databrowser(cfg, data_clean_ica);


