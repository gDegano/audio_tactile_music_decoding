function mtrf_decoding_singleLag_crossGenAT_TempoOut_synt(sjs,opts)
% mtrf_decoding_singleLag_crossGenAT_TempoOut_synt  Envelope decoding, cross-modal generalization (surrogate control).
%
%   Surrogate/permutation control for the cross-modal generalization
%   envelope decoding.
%   Saves results to S<subj>/Env/mTRF_TempCrossModGen_noBeat_synt_AKernel.mat.
%
%   Inputs:
%     sjs   subject number
%     opts  options struct (filter-bank params, new_freq, data_root, stim_file)


%% ------------------------------
% ---------- SETTINGS -----------
% -------------------------------

subj=sjs;

% Fs music
Fs_music=44100;
% Runs
num_runs=16;

minLag=0;
maxLag=500;

clc
disp(maxLag)
disp(subj)
%% LOADING...

% LOADING DATA ...

% LOADING DATA ...
% Data root: use opts.data_root if provided, else the cluster default
if isfield(opts,'data_root'); folderO = opts.data_root; else; folderO = '/vol/mbccn1/gdegano/ATmusic/EEG/'; end

folder=[folderO,'S',num2str(subj),'/'];
folder2=[folderO,'IDX/Wake/Index melodies/'];
load([folder,'Session1/data.mat']);
Dall{1,1}=data;
load([folder,'Session2/data.mat']);
Dall{2,1}=data;

data = ft_appenddata([], Dall{:});

% Filter at 30Hz!
cfg             = [];
cfg.channel     = 'all';
cfg.bpfilter    = 'yes';
cfg.bpfreq      = [0.3 30]; % General filtering (FIR filter)
data   = ft_preprocessing(cfg,data);

% Stimulus matrix: use opts.stim_file if provided, else the cluster default
if isfield(opts,'stim_file'); stim_file = opts.stim_file; else; stim_file = '/vol/mbccn1/gdegano/ATmusic/stimuli_matrix.mat'; end
load(stim_file)


%% TESTING

X=load([folder,'/Env/mTRF_SingleTime_noBeatlagged_synt_audio100.mat']);
G_AT{1,1}=X.save_corr{1,1}.model.g;
G_AT{2,1}=X.save_corr{2,1}.model.g;
C_AT{1,1}=X.save_corr{1,1}.model.c;
C_AT{2,1}=X.save_corr{2,1}.model.c;

crossVAl{1}=X.save_corr{1,1}.crossval;
crossVAl{2}=X.save_corr{2,1}.crossval;

for condition=1:2
    
    cfg           = [];
    cfg.trials = data.trialinfo==condition;
    cfg.channel   = {'all'};
    data_cond = ft_selectdata(cfg, data);

    %% Selection data
    if condition==1
        IDX=[];
        MEL12=[];
        for i=1:num_runs
            load_idx=load([folder2,'s0',num2str(subj),'/idx_matrix_s0',num2str(subj),'_r0',num2str(i)]);
            temp_idx=squeeze(load_idx.idx_matrix(condition,:,2));
            temp_mel12=squeeze(load_idx.list_12Mel(condition,:));
            IDX=[IDX; temp_idx'];
            MEL12=[MEL12; temp_mel12'];
        end
    else
        IDX=[];
        MEL12=[];
        for i=1:num_runs
            load_idx=load([folder2,'s0',num2str(subj),'/idx_matrix_s0',num2str(subj),'_r0',num2str(i)]);
            temp_idx=squeeze(load_idx.idx_matrix(condition,:,1));
            temp_mel12=squeeze(load_idx.list_12Mel(condition,:));
            IDX=[IDX; temp_idx'];
            MEL12=[MEL12; temp_mel12'];
        end
    end
	% surrogate generation.... permutation of trials 
	MEL12=MEL12(randperm(length(MEL12)));
    
	%% Envelope extraction and Artifact removal

    disp(' ')
    disp('--- MUSIC ENV EXTRACTION ----')
    disp(' ')

    % Param for indexing music
    length_stim = 28;
    clear data_env
    clear data_tempo

    for i=1:length(data_cond.trial)

        disp(['Trial #',num2str(i)])

        idx_stim_rec=IDX(i);
        idx_mel12=MEL12(i);
        % Recreate stimuli
        music_stimuli(1,:)=[stimuli_matrix{idx_mel12}(:,idx_stim_rec,1)'];

        % Envelope
        [ envelope_music ] = GD_envelope_extraction(music_stimuli,Fs_music,opts);

        % Cutting and initializing envelope data structure
        data_env.trial{1,i}=envelope_music;
        % adding beat as delta each second
        tTempo = 0:1/Fs_music:length_stim; % seconds

        % as train of deltas
        tempo_deltas=zeros(1,length(envelope_music));
        tempo_deltas(1:Fs_music:end)=1;
        data_tempo.trial{1,i}=tempo_deltas;

        % Alternative beat representation: a 1-Hz sine wave instead of the
        % delta train above (kept for reference; not used).
        %as sinewaves
        %         F = 1; % Sine wave frequency (hertz)
        %         data_tempo.trial{1,i} = sin(2*pi*F*tTempo);

        data_env.time{1,i}=0:1/Fs_music:length_stim;
        data_tempo.time{1,i}=tTempo;

        data_env.trialinfo(i,1)=condition;
        data_tempo.trialinfo(i,1)=condition;

    end

    % fake channel label
    data_env.label={'Cz'};
    data_env.fsample=Fs_music;

    data_tempo.label={'Fz'};
    data_tempo.fsample=Fs_music;

    % Resampling to env sampling rate
    cfg           = [];
    cfg.resamplefs = opts.new_freq;
    [data_env_resamp] = ft_resampledata(cfg, data_env);

    cfg           = [];
    cfg.resamplefs = opts.new_freq;
    [TEMPO] = ft_resampledata(cfg, data_tempo);

    % Resampling to EEG sampling rate
    cfg           = [];
    cfg.resamplefs = opts.new_freq;
    [data_cond_resamp] = ft_resampledata(cfg, data_cond);

    % Redefine trl
    cfg        = [];
    cfg.trials = 'all';
    cfg.toilim = [0 length_stim];
    data_final = ft_redefinetrial(cfg,data_cond_resamp);

    %% Regression

    disp('Running GLM...')
    ENVELOPES=data_env_resamp;

    data_reg=[];
    beat_reg=[];
    for i=1:length(data_final.trial)

        data_reg=[data_reg; zscore(data_final.trial{1,i}')];
        beat_reg=[beat_reg; zscore(TEMPO.trial{1,i}')];

    end

    % Alternative: regress the beat out with a plain GLM instead of the mTRF
    % model below (kept for reference; not used).
    %     Xbeat=[ones(length(beat_reg),1), beat_reg];
    %     b1 = Xbeat\data_reg;
    %     resData = data_reg-Xbeat*b1;

    [gtempo,~,contempo] = mTRFtrainSINGLE(beat_reg,data_reg,opts.new_freq,1,0,500,1);
    dataestTempo = mTRFpredictSINGLE(beat_reg,data_reg,gtempo,opts.new_freq,1,0,500,contempo);
    resData = data_reg-dataestTempo;


    DATA=data_final;
    for i=1:length(data_final.trial)
        step=length(data_final.time{1,i});
        DATA.trial{1,i}=resData(((i-1)*step)+1:i*step,:)';
    end

    disp('GLM Done!')

    %% mTRF

    % Num Folds
    n_folds=8;
    clear best_val MSE best_corr
    vec_cross_val=crossVAl{condition}(1,:);
    gridsLag=minLag:1/opts.new_freq:(maxLag/1000);
    Tlagt=-15:6:31;
    Tlag=Tlagt(randperm(length(Tlagt)));


    for lagIter1=1:length(gridsLag)
        
        disp(['Lag, ',num2str(gridsLag(lagIter1)*1000)])
        
        for outer_loop=1:n_folds

            % Selection of the data
            mask=vec_cross_val==outer_loop;
            cfg           = [];
            cfg.channel   = {'all'};
            cfg.method    = 'trial';
            cfg.trials    = mask;
            data_sel = ft_selectdata(cfg, DATA);
            env_sel = ft_selectdata(cfg, ENVELOPES);
            % create training dataset
            data_val=[];
            env_val=[];
            for i=1:length(data_sel.trial)
                
                step=length(data_sel.time{1,i});
                data_val=[data_val; zscore(data_sel.trial{1,i}')];
                env_val=[env_val; zscore(env_sel.trial{1,i}')];
                
            end

            shiftOffset=Tlag(outer_loop);
            env_val=circshift(env_val,round(opts.new_freq*30)+shiftOffset);
            
            for lagIter2=1:length(gridsLag)
                
                iterLag=gridsLag(lagIter2)*1000;
                
                g=G_AT{abs(condition-3)};
                con=G_AT{abs(condition-3)};
                [~,best_val(outer_loop,lagIter2),~,MSE(outer_loop,lagIter2)] = mTRFpredictSINGLE(env_val,data_val,g{outer_loop,lagIter1},opts.new_freq,-1,iterLag,iterLag,con{outer_loop,lagIter1});
                
            end
        end
        best_valLag(lagIter1,:)=mean(best_val,1);
        MSE_valLag(lagIter1,:)=mean(MSE,1);
        vec_cross_valLag(lagIter1,:)=vec_cross_val;
    end
    
    save_corr{condition,1}.outer=best_valLag;
    save_corr{condition,1}.outerMSE=MSE_valLag;
    save_corr{condition,1}.crossval=vec_cross_valLag;
    save_corr{condition,1}.surrMel=MEL12;

end

save([folder,'/Env/mTRF_TempCrossModGen_noBeat_synt_AKernel.mat'], 'save_corr','-v7.3');