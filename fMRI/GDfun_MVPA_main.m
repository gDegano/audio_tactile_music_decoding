function GDfun_MVPA_main(sjs)
% GDfun_MVPA_main  Driver for the MVPA decoding analysis (one subject).
%
%   Adds the required toolboxes to the path and runs the selected MVPA analysis
%   for subject sjs. Launched per subject by GD_runbatchfMRI.slurm.

% ---- Paths & toolboxes ----
paths = GDfun_fMRI_config();
addpath(fullfile(paths.code_root,'spm12'))
addpath(fullfile(paths.code_root,'decoding_toolbox'))
addpath(fullfile(paths.code_root,'decoding_toolbox/design'))

% Run the selected MVPA analysis (swap in another as needed):
GDfun_MVPA_runROI(sjs)
% GDfun_GLM_MVPA(sjs)       % estimate the MVPA first-level GLM
% GDfun_MVPA_runNorm(sjs)   % whole-brain searchlight (normalized)

end
