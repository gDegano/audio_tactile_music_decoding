clear
clc
close all

% EEG preprocessing script for AT experiment
%
% Overview:
%
% 1.) Trial segmentation 
% 2.) Manual check
% 3.) Rereferencing and saving
%
%   Ground: AFz
%   Ref.  : FCz

% ------
% Dec,2019 Giulio,Degano 
% Phd candidate 
% University of Birmingham
% GXD606@student.bham.ac.uk

%% ------------------------------
% ------- CONFIGURATION ---------
% -------------------------------
% Edit these for your environment:
code_path = 'C:\GXD606\My GitHub\Data-Analysis-Project-2\';  % folder containing AT_wake_segment_fun
raw_root  = 'Z:\noppeneu-cortical-track-sleep\AT music\EEG'; % root of the raw BrainVision recordings
subj      = 12;   % subject number
session   = 2;    % recording session

%% ------------------------------
% ------- LOADING DATASET -------
% -------------------------------
addpath(code_path)
cd([raw_root,'\S',num2str(subj),'\Raw\Session ',num2str(session)]);
% Trial selection function -- Triggers from LabJack
FunctionForTrial = 'AT_wake_segment_fun';

% Initialize Dataset and Header file
listing = dir('*.eeg');
disp('----- Selection of the Dataset -----')
for i=1:length(listing)
    disp([num2str(i),': ',listing(i).name])
end
prompt = 'Insert number dataset: ';
selection = input(prompt);
dataset = listing(selection).name;
hdr = [dataset(1:end-4), '.vhdr'];

%% ------------------------------
% ----- TRIAL SEGMENTATION ------
% -------------------------------

% Trial specification
EventType ='Stimulus';
length_stim = 28;
prestim = 1;
poststim = length_stim;

% Define trials
cfg                     = [];
cfg.dataset             = dataset;
cfg.headerfile          = hdr;
cfg.trialdef.eventtype  = EventType;
cfg.trialdef.prestim    = prestim; % ATT: Depend from type of stimulation (short or long one)
cfg.trialdef.poststim   = poststim; % ATT: Depend from type of stimulation (short or long one)
cfg.trialfun            = FunctionForTrial; % My default function for trial segmentation
cfg                     = ft_definetrial(cfg); 
trl=cfg.trl;

% Filtering and general preproc
cfg             = [];
cfg.dataset     = dataset;
cfg.headerfile  = hdr;
cfg.channel     = 'all';
cfg.bsfilter    = 'yes';     % Delete line noise and harmonics (FIR filter)
cfg.bsfreq      = [48 52; 98 102; 148 152];
cfg.bpfilter    = 'yes';
cfg.bpfreq      = [0.3 150]; % General filtering (FIR filter)
cfg.bpfiltord   = 2;
data_filtered  = ft_preprocessing(cfg);

cfg = [];
cfg.trl = trl;
data_seg = ft_redefinetrial(cfg, data_filtered);

% Plotting and manual check
cfg = [];
cfg.viewmode   = 'vertical';
cfg.continuous = 'no';
cfg.channel    = 'all';
cfg = ft_databrowser(cfg, data_seg);

artifact_to_save=cfg.artfctdef.visual.artifact;

%% ------------------------------
% --- BAD CHANNELS AND REREF ---
% -------------------------------

cfg=[];
%cfg.latency = [0 30];
cfg.method = 'trial';
[data_seg] = ft_rejectvisual(cfg, data_seg);

[replace_channels]=setdiff(data_filtered.label,data_seg.label);

if ~isempty(replace_channels)
    
    cfg=[];
    cfg.method        = 'triangulation' ;
    cfg.template      = 'elec1010_neighb.mat';
    cfg.layout        = 'elec1010.lay';
    cfg.channel       = 'all';
    neighbours        = ft_prepare_neighbours(cfg, data_seg);
    
    cfg                      = [];
    cfg.badchannel           = replace_channels;
    cfg.layout               = 'elec1010.lay';
    cfg.method               = 'spline';
    cfg.neighbours           = neighbours;
    cfg.neighbourdist        = 0.13;
    data_clean          = ft_channelrepair(cfg,data_seg);
    
else
    
    data_clean=data_seg;
    
end

% Rereferencing to avg
cfg            =[];
cfg.reref      = 'yes'; % recorded with FCz as ref
cfg.refchannel = {'TP10','TP9'};
data= ft_preprocessing(cfg, data_clean);

% For analysis
cfg = [];
cfg.artfctdef.visual.artifact = artifact_to_save;
cfg.artfctdef.reject          = 'complete';
cfg.artfctdef.feedback ='no';
data_rejautom = ft_rejectartifact(cfg, data);

% Demean
% cfg = [];
% cfg.demean = 'yes';
% cfg.baselinewindow  = [-prestim 0];
% data = ft_preprocessing(cfg, data_reref2);

if subj==4
    if selection==4
        % Selection of the data
        mask=boolean([ones(36,1); zeros(18,1)]);
        cfg           = [];
        cfg.channel   = {'all'};
        cfg.method    = 'trial';
        cfg.trials    = mask;
        data = ft_selectdata(cfg, data);
    end
end

% Saving
prompt = 'Do you want to save?(y/n) ';
selection2 = input(prompt,'s');
if strcmp(selection2,'y')
    prompt = 'Name of the file: ';
    namef = input(prompt,'s');
    save([pwd,'\',namef], 'data','artifact_to_save','-v7.3');
end

