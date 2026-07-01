function GDfun_GLM_Beat_makeRegs(sjs,regT)
% GDfun_GLM_Beat_makeRegs  First-level GLM to generate envelope PM regressors.
%
%   Fits a first-level model for subject sjs whose parametric modulators are
%   the two melody envelopes (order set by regT), writing the design into
%   "glm_Beat_reg1"/"glm_Beat_reg2". The resulting regressor columns are later
%   extracted by GDfun_GLM_Beat_getRegressors.
%
%   Inputs:
%     sjs   subject index (1-12)
%     regT  envelope ordering (1 = env1 then env2, else env2 then env1)

paths   = GDfun_fMRI_config();
folderO = paths.data_root;

sjsstr = {'1','2','3','4','5','6','7','8','9','10','11','12'};

SUBJ=['S',sjsstr{sjs}];
if str2num(sjsstr{sjs})>=10
    PID=['sub-MU',sjsstr{sjs}];
else
    PID=['sub-MU0',sjsstr{sjs}];
end
if regT==1
    matlabbatch{1}.spm.stats.fmri_spec.dir = {[folderO,SUBJ,'/glm_Beat_reg1']};
else
    matlabbatch{1}.spm.stats.fmri_spec.dir = {[folderO,SUBJ,'/glm_Beat_reg2']};
end
matlabbatch{1}.spm.stats.fmri_spec.timing.units = 'secs';
matlabbatch{1}.spm.stats.fmri_spec.timing.RT = 1.55;
matlabbatch{1}.spm.stats.fmri_spec.timing.fmri_t = 20;
matlabbatch{1}.spm.stats.fmri_spec.timing.fmri_t0 = 11;

folder=fullfile(folderO,SUBJ,'prep_nostc');

runlist = dir([folder,'/s8wua', PID ,'_task_mu*.nii']);
rplist = dir([folder,'/rp_a',PID,'_task_mu_bold*.txt']);
rpnames = {rplist.name}';

numruns = 16;
filenames = {runlist.name}';
numDynamics=400;
disp([num2str(length(filenames)) ' files found for preprocessing']);

for iRuns = 1:numruns
    for iDynams = 1:numDynamics
        imageList{iRuns,iDynams} = [fullfile(folder,filenames{iRuns}) ',' num2str(iDynams)];
    end
end

% Alternative beat regressor: a sine wave at the microtime resolution
% (kept for reference; the resampled delta-train version below is used).
% TsMicro=matlabbatch{1}.spm.stats.fmri_spec.timing.RT/20;
% timeD=0:TsMicro:28;
% tempBeat=sin(2*pi*timeD);
%
% Beat=repmat(tempBeat,1,3);

FsAudio=44100;
tOriginal=0:1/FsAudio:28;
sOriginal=zeros(1,length(tOriginal));
sOriginal(1:FsAudio:end)=1;
tempB=resample(sOriginal,matlabbatch{1}.spm.stats.fmri_spec.timing.fmri_t,matlabbatch{1}.spm.stats.fmri_spec.timing.RT*FsAudio);
Beat=repmat(zscore(tempB),1,3);


for iRuns = 1:numruns
    
    load([folderO,SUBJ,'/onsets/20mtOnsetsRun',num2str(iRuns),'.mat']);

    Env=load([folderO,SUBJ,'/PMrun/20mtEnvPMrun',num2str(iRuns),'.mat']);
    Env2=load([folderO,SUBJ,'/PMrun/20mtEnvPMrun',num2str(iRuns),'_mel2.mat']);

    
    % SCANS
    %    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).scans=imageList(iRuns,:)';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).scans={fullfile(folder,filenames{iRuns})};
    cond=1;
    
    % Tactile
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).name = 'T_uni';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).onset = new_onsets{1,cond};
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).duration = 0;
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).tmod = 0;

    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).name = 'PM_T_uni_beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).param = Beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).poly = 1;
    
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).name = 'PM_T_uni_env';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).param = Env.PM{cond}';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).poly = 1;
    
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).orth = 1;
    cond=cond+1;
    
    
    % audio
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).name = 'A_uni';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).onset = new_onsets{1,cond};
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).duration = 0;
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).tmod = 0;
    % PM

    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).name = 'PM_A_uni_beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).param = Beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).poly = 1;

    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).name = 'PM_A_uni_env';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).param = Env.PM{cond}';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).poly = 1;
    
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).orth = 1;
    cond=cond+1;
    
    
    % ATc
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).name = 'AT_cong';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).onset = new_onsets{1,cond};
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).duration = 0;
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).tmod = 0;
    % PM

    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).name = 'PM_AT_cong_beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).param = Beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).poly = 1;
    
    
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).name = 'PM_AT_cong_env';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).param = Env.PM{cond}';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).poly = 1;
    
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).orth = 1;
    cond=cond+1;
    
    
    % ATi
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).name = 'AT_inc';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).onset = new_onsets{1,cond};
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).duration = 0;
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).tmod = 0;
    % PM

    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).name = 'PM_AT_inc_beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).param = Beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).poly = 1;
    
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).name = 'PM_AT_inc_env';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).param = Env.PM{cond}';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).poly = 1;
    
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).orth = 1;
    cond=cond+1;
    
    
    % Acp
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).name = 'A_cp';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).onset = new_onsets{1,cond};
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).duration = 0;
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).tmod = 0;
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod = struct('name', {}, 'param', {}, 'poly', {});

    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).name = 'PM_Acp_beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).param = Beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).poly = 1;

    if regT==1


        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).name = 'PM_Acp_env1';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).param = Env.PM{cond}';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).poly = 1;

        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).name = 'PM_Acp_env2';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).param = Env2.PM{cond}';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).poly = 1;
    else

        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).name = 'PM_Acp_env2';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).param = Env2.PM{cond}';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).poly = 1;

        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).name = 'PM_Acp_env1';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).param = Env.PM{cond}';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).poly = 1;
    end


    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).orth = 1;
    cond=cond+1;
    
    
    % ATcp
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).name = 'AT_cp';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).onset = new_onsets{1,cond};
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).duration = 0;
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).tmod = 0;
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod = struct('name', {}, 'param', {}, 'poly', {});

    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).name = 'PM_ATcp_beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).param = Beat';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(1).poly = 1;


    if regT==1
        

        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).name = 'PM_ATcp_env1';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).param = Env.PM{cond}';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).poly = 1;

        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).name = 'PM_ATcp_env2';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).param = Env2.PM{cond}';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).poly = 1;
    else
        
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).name = 'PM_ATcp_env2';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).param = Env2.PM{cond}';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(2).poly = 1;

        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).name = 'PM_ATcp_env1';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).param = Env.PM{cond}';
        matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).pmod(3).poly = 1;
    end
    
    
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(cond).orth = 1;
    
    % Resp
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(7).name = 'Resp';
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(7).onset = new_onsets{1,7};
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(7).duration = 0;
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(7).pmod = struct('name', {}, 'param', {}, 'poly', {});
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(7).tmod = 0;
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).cond(7).orth = 1;
    
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).multi = {''};
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).regress = struct('name', {}, 'val', {});
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).multi_reg = {
        fullfile(folder, rpnames{iRuns})
        };
    matlabbatch{1}.spm.stats.fmri_spec.sess(iRuns).hpf = 128;
    
    matlabbatch{1}.spm.stats.fmri_spec.fact = struct('name', {}, 'levels', {});
    matlabbatch{1}.spm.stats.fmri_spec.bases.hrf.derivs = [0 0];
    matlabbatch{1}.spm.stats.fmri_spec.volt = 1;
    matlabbatch{1}.spm.stats.fmri_spec.global = 'None';
    matlabbatch{1}.spm.stats.fmri_spec.mthresh = 0.8;
    matlabbatch{1}.spm.stats.fmri_spec.mask = {''};
    matlabbatch{1}.spm.stats.fmri_spec.cvi = 'AR(1)';

end

spm_jobman('run', matlabbatch);

