function GDfun_GLM_main(sjs)
% GDfun_GLM_main  Driver for the first-level GLM analysis (one subject).
%
%   Adds the required toolboxes to the path and runs the selected GLM analysis
%   for subject sjs.

% ---- Paths & toolboxes ----
paths = GDfun_fMRI_config();
addpath(fullfile(paths.code_root,'spm12'))
addpath(fullfile(paths.code_root,'decoding_toolbox'))
addpath(fullfile(paths.code_root,'decoding_toolbox/design'))

% Run the selected first-level analysis (swap in another as needed):
GDfun_GLM_fullBeat_manual_Contrast(sjs)
% GDfun_GLM_fullBeatModel(sjs)   % (re)estimate the full beat GLM
% GDfun_GLM_secondLevel()        % group second level (run manually, not in the batch)

end
