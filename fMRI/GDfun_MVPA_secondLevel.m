function GDfun_MVPA_secondLevel(sjs)
% GDfun_MVPA_secondLevel  Group (second-level) MVPA one-sample t-test.
%
%   For the condition indexed by sjs (into ALL_COND), builds and estimates a
%   second-level one-sample t-test over the 12 subjects' normalised searchlight
%   accuracy maps (full model). Writes to FullModel_MVPA_SecondLevel/<cond>.
%
%   Input: sjs  index into the ALL_COND list (selects which contrast)

paths   = GDfun_fMRI_config();
folderS = paths.ssubj_mvpa;

cnt=1;

% AT vs A block
ALL_COND{cnt,1} = 'AT_A_block';
cnt=cnt+1;

% AT vs T block
ALL_COND{cnt,1} = 'AT_T_block';
cnt=cnt+1;

% ATc vs ATi block
ALL_COND{cnt,1} = 'ATc_ATi_block';
cnt=cnt+1;

% ATcp vs Acp block
ALL_COND{cnt,1} = 'ATcp_Acp_block';
cnt=cnt+1;

% ATcp vs T block
ALL_COND{cnt,1} = 'ATcp_T_block';
cnt=cnt+1;


%%%%%%%%%%%%%%

% AT vs A beat
ALL_COND{cnt,1} = 'AT_A_beat';
cnt=cnt+1;

% AT vs T beat
ALL_COND{cnt,1} = 'AT_T_beat';
cnt=cnt+1;

% ATc vs ATi beat
ALL_COND{cnt,1} = 'ATc_ATi_beat';
cnt=cnt+1;

% ATcp vs Acp beat
ALL_COND{cnt,1} = 'ATcp_Acp_beat';
cnt=cnt+1;

% ATcp vs T beat
ALL_COND{cnt,1} = 'ATcp_T_beat';
cnt=cnt+1;


%%%%%%%%%%%%%%

% AT vs A env
ALL_COND{cnt,1} = 'AT_A_env';
cnt=cnt+1;

% AT vs T env
ALL_COND{cnt,1} = 'AT_T_env';
cnt=cnt+1;

% ATc vs ATi env
ALL_COND{cnt,1} = 'ATc_ATi_env';
cnt=cnt+1;

% ATcp vs Acp env
ALL_COND{cnt,1} = 'ATcp_cong_Acp_env';
cnt=cnt+1;

% ATcp vs T env
ALL_COND{cnt,1} = 'ATcp_cong_T_env';
cnt=cnt+1;

% ATcp cong vs ATcp inc env
ALL_COND{cnt,1} = 'ATcp_cong_ATcp_incong_env';
cnt=cnt+1;

% running
COND=ALL_COND{sjs};

folder1=paths.ssubj_mvpa;
folderO=[paths.mvpa_2ndlevel_full,COND];

mkdir(folderO)

matlabbatch{1}.spm.stats.factorial_design.dir = {[folderO]};
matlabbatch{1}.spm.stats.factorial_design.cov = struct('c', {}, 'cname', {}, 'iCFI', {}, 'iCC', {});
matlabbatch{1}.spm.stats.factorial_design.multi_cov = struct('files', {}, 'iCFI', {}, 'iCC', {});
matlabbatch{1}.spm.stats.factorial_design.masking.tm.tm_none = 1;
matlabbatch{1}.spm.stats.factorial_design.masking.im = 1;
matlabbatch{1}.spm.stats.factorial_design.masking.em = {''};
matlabbatch{1}.spm.stats.factorial_design.globalc.g_omit = 1;
matlabbatch{1}.spm.stats.factorial_design.globalm.gmsca.gmsca_no = 1;
matlabbatch{1}.spm.stats.factorial_design.globalm.glonorm = 1;

for i=1:12
	
	SUBJ=['S',num2str(i)];
	folder=fullfile(folder1,SUBJ,'MVPA_ST',COND);
	
	filenames = [folder,'/s8wres_accuracy_minus_chance.nii'];

	matlabbatch{1}.spm.stats.factorial_design.des.t1.scans{i,1} = filenames;
end



spm_jobman('run', matlabbatch);

cd([folderO]);
load SPM;
spm_spm(SPM);