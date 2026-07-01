function GDfun_GLM_fullBeat_manual_Contrast(sjs)
% GDfun_GLM_fullBeat_manual_Contrast  Define/estimate the beat-GLM t-contrasts.
%
%   Builds the manual set of t-contrasts (per condition: Tactile, Audio, ATc,
%   ATi, Acp, ATcp; each also split into Beat and Env parametric modulators)
%   on the first-level "glm_Beat_Orth" model for subject sjs, and runs them
%   via SPM's job manager.
%
%   Input: sjs  subject index (1-12)

paths   = GDfun_fMRI_config();
folderO = paths.data_root;

sjsstr = {'1','2','3','4','5','6','7','8','9','10','11','12'};

SUBJ=['S',sjsstr{sjs}];

%% t contrast

matlabbatch_contrast{1}.spm.stats.con.delete = 1;
sessScale = 'repl';

matlabbatch_contrast{1}.spm.stats.con.spmmat = {[folderO,SUBJ,'/glm_Beat_Orth','/SPM.mat']};

% Block

cnt=1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['Tactile'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['Audio'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,3) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['ATc'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,6) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['ATi'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,9) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['Acp'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,12) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['ATcp'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,14) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;


% Beat

matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['Tactile_Beat'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [0 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['Audio_Beat'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,4) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['ATc_Beat'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,7) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['ATi_Beat'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,10) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['Acp_Beat'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,13) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['ATcp_Beat'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,15) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;

% Env

matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['Tactile_Env'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [0 0 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['Audio_Env'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,5) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['ATc_Env'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,8) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['ATi_Env'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,11) 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['Acp_Env'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,17) .5 0 .5];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['ATcp_Env1'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,17) 0 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.name = ['ATcp_Env2'];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.weights = [zeros(1,17) 0 0 0 1];
matlabbatch_contrast{1}.spm.stats.con.consess{cnt}.tcon.sessrep = sessScale;
cnt=cnt+1;


spm_jobman('run', matlabbatch_contrast);