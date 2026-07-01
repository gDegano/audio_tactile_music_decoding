function GDfun_GLM_main_SLevels(sjs)
% GDfun_GLM_main_SLevels  Driver for the group (second-level) analyses.
%
%   Adds the required toolboxes to the path and runs the selected second-level
%   analysis. Launched by GD_runbatchSecondLevels.slurm (array 1-3).

% ---- Paths & toolboxes ----
paths = GDfun_fMRI_config();
addpath(fullfile(paths.code_root,'spm12'))
addpath(fullfile(paths.code_root,'decoding_toolbox'))
addpath(fullfile(paths.code_root,'decoding_toolbox/design'))

% Run the selected second-level analysis (swap in another as needed):
GDfun_MVPA_secondLevel_3models(sjs)
% GDfun_GLM_secondLevel()       % GLM group second level
% GDfun_MVPA_secondLevel(sjs)   % MVPA group second level (full model)

end
