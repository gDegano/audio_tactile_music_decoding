function GDfun_GLM_secondLevel()
% GDfun_GLM_secondLevel  Group (second-level) GLM one-way ANOVAs.
%
%   Builds and estimates second-level SPM factorial (ANOVA) designs over the
%   12 subjects' first-level contrast images, looping the Block / Beat / Env
%   contrast families. Run manually (not part of the batch).

paths   = GDfun_fMRI_config();
folderO = paths.glm_2ndlevel;
folder1 = paths.data_root;
Level=1;
for K={'Block','Beat','Env'}

    matlabbatch{1}.spm.stats.factorial_design.dir = {[folderO,K{1}]};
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
    if Level==1
        CONTS=[1:6];
    end
    if Level==2
        CONTS=[7:12];
    end
    if Level==3
        CONTS=[13:19];
    end

    for j=CONTS
        for i=1:12

            SUBJ=['S',num2str(i)];
            folder=[folder1,SUBJ,'/glm_Beat_Orth/'];
            filenames = [folder,'con_',sprintf( '%04d', j ),'.nii'];

            matlabbatch{1}.spm.stats.factorial_design.des.anova.icell(cnt).scans{i,1} = filenames;
        end
        cnt=cnt+1;
    end

    spm_jobman('run', matlabbatch);

    cd([folderO,K{1}]);
    load SPM;
    spm_spm(SPM);

    Level=Level+1;
end

end