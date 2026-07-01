clc
clear

% GD_AT_EEG_source_test  Source-localization sketch (exploratory).

%% ---- CONFIGURATION (edit for your environment) ----
ft_path  = 'C:\GXD606\fieldtrip';  % fieldtrip toolbox
spm_path = 'C:\GXD606\spm12';      % SPM12 toolbox
eeg_root = 'Z:\noppeneu-cortical-track-sleep\AT music\EEG';  % EEG data root
mri_root = 'Z:\noppeneu-cortical-track-sleep\AT music\fMRI'; % anatomical MRI root
subject  = 1;   % subject number
session  = 1;   % recording session

addpath(ft_path)
addpath(spm_path)
addpath(fullfile(ft_path,'external','freesurfer'))

%% Source loc example
load([eeg_root,'\S',num2str(subject),'\Raw\Session ',num2str(session),'\data.mat'])

cfg            =[];
cfg.reref      = 'yes'; % recorded with FCz as ref
cfg.refchannel = 'all';
dataRefAVG= ft_preprocessing(cfg, data);

cfg = [];
cfg.trials = dataRefAVG.trialinfo == 2;
dataTrial = ft_redefinetrial(cfg, dataRefAVG);

% cfg = [];
% cfg.method    = 'mtmfft';
% cfg.output    = 'powandcsd';
% cfg.taper  = 'dpss';
% cfg.tapsmofrq = 4;
% cfg.foilim    = [1 5];
% freqPost = ft_freqanalysis(cfg, dataTrial);


%% read mri

mri = ft_read_mri([mri_root,'\S',num2str(subject),'\prep_nostc\msub-MU0',num2str(subject),'_T1w_orig.nii']);

cfg          = [];
cfg.method   = 'interactive';
cfg.coordsys = 'ctf';
mri          = ft_volumerealign(cfg, mri);

filename = fullfile([eeg_root,'\S',num2str(subject)], 'S1_20190318_01.pos');
headshape = ft_read_headshape(filename);
headshape = ft_convert_units(headshape, 'mm');

% ft_determine_coordsys(mri, 'interactive', 'no')
% ft_plot_headshape(headshape);

cfg = [];
cfg.method = 'headshape';
cfg.headshape.interactive = 'yes';
cfg.headshape.icp = 'yes';
cfg.headshape.headshape = headshape;
cfg.coordsys = 'ctf';
cfg.spmversion = 'spm12';
mri_realigned = ft_volumerealign(cfg, mri);

ft_determine_coordsys(mri_realigned, 'interactive', 'no')
ft_plot_headshape(headshape);

cfg = [];
cfg.tissue = 'brain';
cfg.spmversion = 'spm12';
seg = ft_volumesegment(cfg, mri_realigned);

cfg = [];
cfg.tissue = 'brain';
cfg.spmversion = 'spm12';
brain_mesh = ft_prepare_mesh(cfg, seg);

cfg        = [];
cfg.method ='singlesphere'; % You can also specify 'openmeeg', 'bemcp', or another method.
headmodel = ft_prepare_headmodel(cfg, brain_mesh);

cfg = [];
cfg.headmodel = headmodel;
cfg.elec = dataTrial.elec; % this being needed here is a silly historical artifact
cfg.resolution = 0.007; % in SI units
cfg.unit = 'm'; % ensure that the sourcemodel is expressed in SI units
sourcemodel = ft_prepare_sourcemodel(cfg);

headshapeDM = ft_read_headshape(filename);
headshapeDM = ft_convert_units(headshapeDM, 'dm');
elec.elecpos=headshapeDM.pos(1:64,:);
elec.label=dataTrial.label;

cfg              = [];
cfg.method       = 'mne';
cfg.grid  = sourcemodel;
cfg.headmodel    = headmodel;
cfg.mne.prewhiten = 'yes';
cfg.mne.lambda    = 3;
cfg.elec = elec;
sourcePost_nocon = ft_sourceanalysis(cfg, dataTrial);







