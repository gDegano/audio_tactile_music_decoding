function GDfun_MVPA_runNorm(sjs)
% GDfun_MVPA_runNorm  Normalise & smooth the searchlight accuracy maps.
%
%   For subject sjs, warps each searchlight accuracy-minus-chance map to MNI
%   space (using the anatomical deformation) and smooths it (8 mm FWHM), for
%   the block/beat/env condition contrasts in ALL_COND.
%
%   Input: sjs  subject index (1-12)

paths   = GDfun_fMRI_config();
folderO = paths.data_root;
folderS = paths.ssubj_mvpa;

sjsstr = {'1','2','3','4','5','6','7','8','9','10','11','12'};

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

SUBJ=['S',sjsstr{sjs}];

PID = ['sub-MU',sprintf('%02d',sjs)];
root=[folderO,SUBJ,'/prep_nostc'];

anatfilename = fullfile(root,[PID '_T1w_orig.nii,1']);

%% NORMALISE FUNCTIONALS (Convert EPI from native to MNI space)

for cond=1:length(ALL_COND)

	COND=ALL_COND{cond};
	condIm=[folderS,SUBJ,'/MVPA_ST/',COND,'/'];

	imageList='res_accuracy_minus_chance.nii';

	[path, name, ext] = fileparts(anatfilename);
	ext = ext(1:4);
	forwarddeformationfilename = fullfile(path,['y_' name ext]);

	filestowrite = [condIm,imageList];

	matlabbatch_normalise{1}.spm.spatial.normalise.write.subj.def = {forwarddeformationfilename};
	matlabbatch_normalise{1}.spm.spatial.normalise.write.subj.resample = {filestowrite};
	matlabbatch_normalise{1}.spm.spatial.normalise.write.woptions.bb = nan(2,3);
	matlabbatch_normalise{1}.spm.spatial.normalise.write.woptions.vox = [2 2 2];
	matlabbatch_normalise{1}.spm.spatial.normalise.write.woptions.interp = 4;
	matlabbatch_normalise{1}.spm.spatial.normalise.write.woptions.prefix = 'w';

	filestowritenorm= [condIm,'w',imageList];

	matlabbatch_smooth_normalised8{1}.spm.spatial.smooth.data = {filestowritenorm};
	matlabbatch_smooth_normalised8{1}.spm.spatial.smooth.fwhm = [8 8 8];
	matlabbatch_smooth_normalised8{1}.spm.spatial.smooth.dtype = 0;
	matlabbatch_smooth_normalised8{1}.spm.spatial.smooth.im = 0;
	matlabbatch_smooth_normalised8{1}.spm.spatial.smooth.prefix = 's8';

	spm_jobman('run', matlabbatch_normalise);
	spm_jobman('run', matlabbatch_smooth_normalised8);

end
end