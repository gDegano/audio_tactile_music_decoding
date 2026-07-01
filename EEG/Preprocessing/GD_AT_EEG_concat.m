clc
clear

% GD_AT_EEG_concat  Concatenate the per-session runs into one dataset.
%   Interactive preprocessing script (part of the AT EEG pipeline).

%% ---- CONFIGURATION (edit for your environment) ----
raw_root = 'Z:\noppeneu-cortical-track-sleep\AT music\EEG'; % root of the raw recordings
subj     = 12;   % subject number
session  = 2;    % recording session

folder=[raw_root,'\S',num2str(subj),'\Raw\Session ',num2str(session),'\'];

listing = dir(folder);
n_sessions=0;
for num_list=1:length(listing)
    if length(listing(num_list).name)>=4
        if strcmp(listing(num_list).name(1:5),'data_')
            n_sessions=n_sessions+1;
        end
    end
end

for NumSession=1:n_sessions
    
    load([folder,'data_',num2str(NumSession),'.mat']);
    
    if subj==1
        if session==2
            if NumSession==1
                % Selection of the data
                mask=boolean([ones(36,1); zeros(7,1)]);
                cfg           = [];
                cfg.channel   = {'all'};
                cfg.method    = 'trial';
                cfg.trials    = mask;
                data = ft_selectdata(cfg, data);
            end
        end
    end
    
    if subj==4
        if session==2
            if NumSession==1
                % Selection of the data
                mask=boolean([ones(18,1); zeros(12,1)]);
                cfg           = [];
                cfg.channel   = {'all'};
                cfg.method    = 'trial';
                cfg.trials    = mask;
                data = ft_selectdata(cfg, data);
            end
            if NumSession==2
                % Selection of the data
                mask=boolean([ones(36,1); zeros(6,1)]);
                cfg           = [];
                cfg.channel   = {'all'};
                cfg.method    = 'trial';
                cfg.trials    = mask;
                data = ft_selectdata(cfg, data);
            end
        end
    end
    
    if subj==5
        if session==1
            if NumSession==1
                % Selection of the data
                mask=boolean([ones(36,1); zeros(1,1)]);
                cfg           = [];
                cfg.channel   = {'all'};
                cfg.method    = 'trial';
                cfg.trials    = mask;
                data = ft_selectdata(cfg, data);
            end
        end
    end
    if subj==8
        if session==1
             if NumSession==1
                % Selection of the data
                mask=boolean([ones(54,1); zeros(18,1)]);
                cfg           = [];
                cfg.channel   = {'all'};
                cfg.method    = 'trial';
                cfg.trials    = mask;
                data = ft_selectdata(cfg, data);
            end
            if NumSession==2
                % Selection of the data
                mask=boolean([ones(36,1); zeros(1,1)]);
                cfg           = [];
                cfg.channel   = {'all'};
                cfg.method    = 'trial';
                cfg.trials    = mask;
                data = ft_selectdata(cfg, data);
            end
        end
    end
    if subj==9
        if session==1
             if NumSession==3
                % Selection of the data
                mask=boolean([ones(18,1); zeros(18,1)]);
                cfg           = [];
                cfg.channel   = {'all'};
                cfg.method    = 'trial';
                cfg.trials    = mask;
                data = ft_selectdata(cfg, data);
             end
        end
    end
    if subj==12
        if session==1
             if NumSession==2
                % Selection of the data
                mask=boolean([ones(18,1); zeros(1,1)]);
                cfg           = [];
                cfg.channel   = {'all'};
                cfg.method    = 'trial';
                cfg.trials    = mask;
                data = ft_selectdata(cfg, data);
             end
        end
    end
    % Resampling EEG
    cfg           = [];
    cfg.resamplefs = 100;
    [data_resamp] = ft_resampledata(cfg, data);
    
    sessionData{NumSession,1}=data_resamp;
    
end

data = ft_appenddata([], sessionData{:});

if length(data.trial)~=144
    error('Smthg wrong!!')
end

save([folder,'\data.mat'], 'data','-v7.3');



