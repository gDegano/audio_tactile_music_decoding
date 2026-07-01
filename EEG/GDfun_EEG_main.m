function GDfun_EEG_main(sjs)
% GDfun_EEG_main  Driver for the envelope-decoding analyses (one subject).
%
%   GDfun_EEG_main(sjs) sets the shared options, adds the required toolboxes
%   to the path, and runs the selected envelope-decoding analysis for subject
%   sjs. Launched per subject by GD_runbatchEEG.slurm.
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
disp('Running envelope reconstruction')

cd('decoding_singletime_env')
mtrf_decoding_singleLag_AKernel_cocktail_TempoOut(sjs,opts)

end
