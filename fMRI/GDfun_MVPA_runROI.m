function [results,cfg] = GDfun_MVPA_runROI(sjs)
% GDfun_MVPA_runROI  ROI-based MVPA (audio-tactile data).
%
%   Like GDfun_MVPA_run but decodes within predefined auditory ROIs (A1, PT,
%   PP) instead of a whole-brain searchlight, for subject sjs. Writes accuracy
%   under ssubj_MVPA/S<n>/MVPA_ROI.
%
%   Input: sjs  subject index (1-12)

disp('%%%%%%%%%%%%%%%%%%%')
disp('%%%% ROI MVPA %%%%')
disp('%%%%%%%%%%%%%%%%%%%')

paths   = GDfun_fMRI_config();
folderO = paths.data_root;
folderS = paths.ssubj_mvpa;

sjsstr = {'1','2','3','4','5','6','7','8','9','10','11','12'};
 
SUBJ=['S',sjsstr{sjs}];

%%
LenTot=27;

%%%%%%%%%%%%%%
cnt=1;

% AT vs A block
ALL_COND{cnt,1} = 'AT_A_block';
coding=[0 0 0 1 0 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;

% AT vs T block
ALL_COND{cnt,1} = 'AT_T_block';
coding=[1 zeros(1,5) 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;

% ATc vs ATi block
ALL_COND{cnt,1} = 'ATc_ATi_block';
coding=[zeros(1,6) 1 0 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;

% ATcp vs Acp block
ALL_COND{cnt,1} = 'ATcp_Acp_block';
coding=[zeros(1,12) 1 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [1 -1];
cnt=cnt+1;

% ATcp vs T block
ALL_COND{cnt,1} = 'ATcp_T_block';
coding=[1 zeros(1,13) 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;


%%%%%%%%%%%%%%

% AT vs A beat
ALL_COND{cnt,1} = 'AT_A_beat';
coding=[0 0 0 0 1 0 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;

% AT vs T beat
ALL_COND{cnt,1} = 'AT_T_beat';
coding=[0 1 0 0 0 0 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;

% ATc vs ATi beat
ALL_COND{cnt,1} = 'ATc_ATi_beat';
coding=[zeros(1,7) 1 0 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [1 -1];
cnt=cnt+1;

% ATcp vs Acp beat
ALL_COND{cnt,1} = 'ATcp_Acp_beat';
coding=[zeros(1,13) 1 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;

% ATcp vs T beat
ALL_COND{cnt,1} = 'ATcp_T_beat';
coding=[0 1 zeros(1,13) 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;


%%%%%%%%%%%%%%

% AT vs A env
ALL_COND{cnt,1} = 'AT_A_env';
coding=[zeros(1,5) 1 0 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;

% AT vs T env
ALL_COND{cnt,1} = 'AT_T_env';
coding=[0 0 1 0 0 0 0 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;

% ATc vs ATi env
ALL_COND{cnt,1} = 'ATc_ATi_env';
coding=[zeros(1,8) 1 0 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [1 -1];
cnt=cnt+1;

% ATcp vs Acp env
ALL_COND{cnt,1} = 'ATcp_cong_Acp_env';
coding=[zeros(1,17) 1 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;

% ATcp vs T env
ALL_COND{cnt,1} = 'ATcp_cong_T_env';
coding=[0 0 1 zeros(1,14) 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [-1 1];
cnt=cnt+1;

% ATcp cong vs ATcp inc env
ALL_COND{cnt,1} = 'ATcp_cong_ATcp_incong_env';
coding=[zeros(1,17) 0 1 0 1];
MASKBIG(cnt,:) = [coding zeros(1,LenTot-length(coding))];
LABELSBIG(cnt,:) = [1 -1];
cnt=cnt+1;

% (debug) visualize the decoding mask/label matrices:
% figure
% subplot(1,2,1)
% imagesc(MASKBIG)
% hold on;
% line([0,27], [5.5,5.5], 'Color', 'r');
% line([0,27], [10.5,10.5], 'Color', 'r');
% hold off;
% subplot(1,2,2)
% imagesc(LABELSBIG)

%%
numSess=16;
mkdir([folderS,SUBJ]);
mkdir([folderS,SUBJ,'/MVPA_ROI/']);
ROIfolder=[paths.atlas,SUBJ];

iROI={[ROIfolder,'/rwA1_lrh.nii'],[ROIfolder,'/rwPT_lrh.nii'],[ROIfolder,'/rwPP_lrh.nii']};

for cond=1:length(ALL_COND)
    
    COND=ALL_COND{cond};

    mkdir([folderS,SUBJ,'/MVPA_ROI/',COND,'/'])

    glmFolder=[folderO,SUBJ,'/glm_Beat_MVPA'];
    workingFolder=[folderS,SUBJ,'/MVPA_ROI/',COND,'/'];
    
    regressor_namesO = design_from_spm(glmFolder);
    condIndex = zeros(0,length(regressor_namesO));
    
    %Specify names of regressors we're interested in
	template = MASKBIG(cond,:);
    mask=[repmat(template,1,numSess) zeros(1,numSess)];
    
    if length(mask)~=size(regressor_namesO,2)
        error('Something wrong with the contrast')
    end
    [betaIndex] = boolean(mask);
    
    % And use the index to filter regressor_names
    regressor_names = regressor_namesO(:,betaIndex);
    
    % getting labels
    labels = LABELSBIG(cond,:);
    
    %Get label names from regressor list
    labelnames = regressor_names(1,cell2mat(regressor_names(2,:))==1)';
    
    %Subselect correct betas
    tempStruct = dir(fullfile(glmFolder,'beta_*.nii'));
    allBetas = {tempStruct.name}';
    relevantBetas = allBetas(betaIndex);
    
    cfg = decoding_defaults;
    cfg.results.dir = workingFolder;
    
    %% Set ROI mask
    
    cfg.analysis = 'roi';
    cfg.files.mask = iROI;
    
    cfg = decoding_describe_data(cfg,labelnames',labels,regressor_namesO,glmFolder);
    cfg.design = make_design_cv(cfg);
    
    events = cfg.files.descr';
    events_labels = cfg.files.label;
    events_betas = cell(size(cfg.files.name,1),1);
    for j = 1:size(events_betas,1)
        events_betas{j} = cfg.files.name{j}(end-27:end);
    end
    design = dataset(events,events_labels,events_betas);
    
    %% Estimation / scaling method

    cfg.scale.method     ='cov';
    cfg.scale.estimation ='all';
    cfg.scale.shrinkage  ='lw';
    cfg.scale.cutoff     =[-Inf Inf];
    SPMpath=fullfile(glmFolder,'SPM.mat');
    [misc.residuals,cfg.files.residuals.chunk] = residuals_from_spm(SPMpath,cfg.files.mask);
    
    % Alternative scaling: min-max (kept for reference; cov shrinkage above is used).
    % cfg.scale.method = 'min0max1';
    % cfg.scale.estimation = 'all';

    cfg.results.output = {'accuracy'};
    cfg.decoding.method = 'classification_kernel';

    
    %% Decoding
    
    % in command window
    cfg.results.overwrite = 1;
    %plot_design(cfg);
    
    if strcmp(cfg.scale.method,'cov')
        passed_data = [];
        [results,cfg] = decoding(cfg,passed_data,misc);
    else
        [results,cfg] = decoding(cfg);
    end
    
end

end