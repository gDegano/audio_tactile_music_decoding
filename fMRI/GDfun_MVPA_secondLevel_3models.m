function GDfun_MVPA_secondLevel_3models(sjs)
% GDfun_MVPA_secondLevel_3models  Group second-level MVPA ANOVA (3 models).
%
%   Runs a second-level ANOVA over the 12 subjects' searchlight accuracy maps
%   for one of three model families selected by sjs: 1 = block, 2 = beat,
%   3 = env. Writes to 3Models_MVPA_SecondLevel/<model>.
%
%   Input: sjs  model selector (1 = block, 2 = beat, 3 = env)

paths = GDfun_fMRI_config();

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

if sjs==1
    ANOVA_n=1:5;
    foldName='MVPA_block';
end
if sjs==2
    ANOVA_n=6:10;
    foldName='MVPA_beat';
end
if sjs==3
    ANOVA_n=11:16;
    foldName='MVPA_env';
end

folder1=paths.ssubj_mvpa;
folderO=[paths.mvpa_2ndlevel_3models,foldName];

mkdir(folderO)

matlabbatch{1}.spm.stats.factorial_design.dir = {[folderO]};
matlabbatch{1}.spm.stats.factorial_design.des.anova.dept = 1;
matlabbatch{1}.spm.stats.factorial_design.des.anova.variance = 1;
matlabbatch{1}.spm.stats.factorial_design.des.anova.gmsca = 0;
matlabbatch{1}.spm.stats.factorial_design.des.anova.ancova = 0;
matlabbatch{1}.spm.stats.factorial_design.cov = struct('c', {}, 'cname', {}, 'iCFI', {}, 'iCC', {});
matlabbatch{1}.spm.stats.factorial_design.multi_cov = struct('files', {}, 'iCFI', {}, 'iCC', {});
matlabbatch{1}.spm.stats.factorial_design.masking.tm.tm_none = 1;
matlabbatch{1}.spm.stats.factorial_design.masking.im = 1;
matlabbatch{1}.spm.stats.factorial_design.masking.em = {''};
matlabbatch{1}.spm.stats.factorial_design.globalc.g_omit = 1;
matlabbatch{1}.spm.stats.factorial_design.globalm.gmsca.gmsca_no = 1;
matlabbatch{1}.spm.stats.factorial_design.globalm.glonorm = 1;

cnt=1;
for j=[ANOVA_n]
    for i=1:12

        % running
        COND=ALL_COND{j};

        SUBJ=['S',num2str(i)];
        folder=fullfile(folder1,SUBJ,'MVPA_ST',COND);

        filenames = [folder,'/s8wres_accuracy_minus_chance.nii'];

        matlabbatch{1}.spm.stats.factorial_design.des.anova.icell(cnt).scans{i,1} = filenames;
    end
    cnt=cnt+1;
end


spm_jobman('run', matlabbatch);

cd([folderO]);
load SPM;
spm_spm(SPM);


end