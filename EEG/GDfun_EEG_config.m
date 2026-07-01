function paths = GDfun_EEG_config()
% GDfun_EEG_config  Central path configuration for the EEG mTRF pipeline.
%
%   paths = GDfun_EEG_config() returns a struct of filesystem locations used
%   by the decoding drivers and analysis functions. Edit the values below to
%   match your environment -- this is the only place paths need to change.
%
%   Fields:
%     paths.code_root  Folder holding the required toolboxes (MyFun, mTRF_1.5,
%                      fieldtrip) that get added to the MATLAB path.
%     paths.data_root  Root of the preprocessed EEG data (per-subject S<n>/).
%     paths.stim_file  .mat file with the stimulus matrix used to reconstruct
%                      the music envelope and beat.

% ---- EDIT THESE FOR YOUR ENVIRONMENT ----
paths.code_root = '/vol/mbccn1/gdegano/ATmusic/Code';
paths.data_root = '/vol/mbccn1/gdegano/ATmusic/EEG/';
paths.stim_file = '/vol/mbccn1/gdegano/ATmusic/stimuli_matrix.mat';

end
