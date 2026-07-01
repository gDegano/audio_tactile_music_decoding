function GDfun_EEG_mainBeat(sjs)
% GDfun_EEG_mainBeat  Driver for the beat-decoding analyses (one subject).
%
%   GDfun_EEG_mainBeat(sjs) sets the shared options, adds the required
%   toolboxes to the path, and runs the selected beat-decoding analysis for
%   subject sjs. Launched per subject by GD_runbatchEEG_Beat.slurm.
%
%   Jan 2023 - gxd606

% ---- Paths & toolboxes ----
paths = GDfun_EEG_config();
addpath(fullfile(paths.code_root,'MyFun'))
addpath(fullfile(paths.code_root,'mTRF_1.5'))
addpath(fullfile(paths.code_root,'fieldtrip'))
ft_defaults

% ---- Shared options ----
% Filter-bank parameters (music envelope extraction)
opts.Hz_min        = 100;
opts.Hz_max        = 8000;
opts.num_freq_band = 8;
% Common resampling frequency (Hz)
opts.new_freq      = 64;
% Data locations (passed through to the analysis functions)
opts.data_root     = paths.data_root;
opts.stim_file     = paths.stim_file;

disp('%%%%%%%%%%%%')
disp('%%%%%%%%%%%%')
disp('%%%%%%%%%%%%')
disp('Running beat reconstruction')

cd('decoding_singletime_beat')
mtrf_decoding_singleLag_AKernel_cocktail_Tempo(sjs,opts)

end
