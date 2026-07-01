clc
clear

% GDfun_MVPA_statsROI  Group stats & plots of the ROI decoding accuracies.
%   Interactive script: loads each subject's ROI accuracies, runs one-sided
%   sign-rank tests against chance (50%), and boxplots them per ROI.

iROI={['rwA1 lrh'],['rwPT lrh'],['rwPP lrh']};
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

sjsstr = {'1','2','3','4','5','6','7','8','9','10','11','12'};
RES=nan(12,cnt,length(iROI));

for i=1:12
    SUBJ=['S',sjsstr{i}];
    for j=1:cnt
        COND=ALL_COND{j};
        load([folderS,SUBJ,'/MVPA_ROI/',COND,'/res_accuracy.mat'])
        RES(i,j,:)=results.accuracy.output;
    end
end

%% plots
chance_value=50;
figure
for CNTplot=1:3

    subplot(1,3,CNTplot)
    data = squeeze(RES(:,:,CNTplot));
    labels = ALL_COND;
    title(iROI{CNTplot})

    for i = 1:size(data, 2)
        p = signrank(data(:,i), chance_value,'tail','right'); % chance_value is the value to test against
        if p < 0.001
            star_str = '***';
        elseif p < 0.01
            star_str = '**';
        elseif p < 0.05
            star_str = '*';
        else
            star_str = '';
        end
        hold on
        plot(i, max(data(:,i)) + 0.05*range(data(:)), 'MarkerSize', 10)
        text(i, max(data(:,i)) + 0.05*range(data(:)), star_str, 'HorizontalAlignment', 'center')
 
    end

    boxplot(data, 'Labels', labels)
    yline(50,'r--')

end
