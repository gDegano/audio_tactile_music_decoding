function GDfun_GLM_Beat_getRegressors(sjs,folder)
% GDfun_GLM_Beat_getRegressors  Extract beat parametric-modulator regressors.
%
%   Reads the first-level SPM.mat for subject sjs (GLM in <folder>), pulls out
%   the beat parametric-modulator columns, and writes them per session as
%   regNew_<i>.txt for reuse in a follow-up GLM.
%
%   Inputs:
%     sjs     subject index (1-12)
%     folder  name of the first-level GLM subfolder under the subject dir

sjsstr = {'1','2','3','4','5','6','7','8','9','10','11','12'};

SUBJ=['S',sjsstr{sjs}];

numSess = 16; % number of sessions
scanNr  = 400; % num scans

disp('===============================')
disp('Masking Regressors')


paths   = GDfun_fMRI_config();
folderO = paths.data_root;

load([folderO,SUBJ,'/',folder,'/SPM.mat']);

template=[zeros(1,12) 0 0 1 0 0 0 1 0 zeros(1,7)];

mask=[repmat(template,1,numSess) zeros(1,16)];
step=sum(template);

if size(SPM.xX.X,2)~=length(mask)
    error('Mask not matching SPM regressor')
end

regressor=SPM.xX.X(:,boolean(mask));
counter=1;
cnt_reg=1;
for i=1:numSess
    scans_pm=regressor(counter:counter+scanNr-1,cnt_reg:cnt_reg+step-1);
    
    dlmwrite([folderO,SUBJ,'/',folder,'/regNew_',num2str(i),'.txt'],scans_pm,'delimiter','\t')
    
    counter=counter+scanNr;
    cnt_reg=cnt_reg+step;
end

end