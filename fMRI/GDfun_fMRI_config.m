function paths = GDfun_fMRI_config()
% GDfun_fMRI_config  Central path configuration for the fMRI GLM/MVPA pipeline.
%
%   paths = GDfun_fMRI_config() returns a struct of filesystem locations used
%   by the fMRI drivers and analysis functions. Edit the values below to match
%   your environment -- this is the only place paths need to change.
%
%   Fields:
%     paths.code_root              Toolboxes added to the path (spm12, decoding_toolbox).
%     paths.data_root              Per-subject preprocessed fMRI data (first-level GLM/MVPA).
%     paths.ssubj_mvpa             Single-subject MVPA accuracy maps.
%     paths.glm_2ndlevel           GLM second-level (group) directory.
%     paths.mvpa_2ndlevel_full     MVPA second-level (group) for the full model.
%     paths.mvpa_2ndlevel_3models  MVPA second-level (group) for the 3-model comparison.
%     paths.atlas                  Per-subject ROI/atlas masks.

% ---- EDIT THESE FOR YOUR ENVIRONMENT ----
paths.code_root             = '/vol/mbccn1/gdegano/ATmusic/Code';
paths.data_root             = '/vol/dcn/biophysics/ccn/gdegano/fMRI/';
paths.ssubj_mvpa            = '/vol/mbccn1/gdegano/ATmusic/fMRI/ssubj_MVPA/';
paths.glm_2ndlevel          = '/vol/mbccn1/gdegano/ATmusic/GLM_second_level/';
paths.mvpa_2ndlevel_full    = '/vol/mbccn1/gdegano/ATmusic/fMRI/FullModel_MVPA_SecondLevel/';
paths.mvpa_2ndlevel_3models = '/vol/mbccn1/gdegano/ATmusic/fMRI/3Models_MVPA_SecondLevel/';
paths.atlas                 = '/vol/mbccn1/gdegano/ATmusic/fMRI/Atlas/';

end
