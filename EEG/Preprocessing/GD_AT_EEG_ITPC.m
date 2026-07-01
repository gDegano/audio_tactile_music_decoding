clc
clear

% GD_AT_EEG_ITPC  Inter-trial phase coherence across subjects (exploratory).

%% ---- CONFIGURATION (edit for your environment) ----
power_root = '\\its-rds.bham.ac.uk\rdsprojects\2017\noppeneu-cortical-track-sleep\AT music\EEG'; % power-spectra root

for i=1:12
    load([power_root,'\S',num2str(i),'\Power\beatpowerTrials.mat'])
    for j=1:6
        spec(i,j,:)=CODNSPEC{1, j}.avg;
    end
end

f=CODNSPEC{1, 1}.f;

avgSpec=squeeze(mean(spec,1));

figure
plot(f(f<8&f>0.5),avgSpec(2,f<8&f>0.5))
hold on
plot(f(f<8&f>0.5),avgSpec(3,f<8&f>0.5))

figure
plot(f(f<8&f>0.5),avgSpec(5,f<8&f>0.5))
hold on
plot(f(f<8&f>0.5),avgSpec(6,f<8&f>0.5))

[pval2]=signrank(squeeze(spec(:,2,30)),squeeze(spec(:,3,30)))
[pval2]=signrank(squeeze(spec(:,5,30)),squeeze(spec(:,6,30)))

figure
boxplot([squeeze(spec(:,2,30)) squeeze(spec(:,3,30))],[1 2],'Labels',{'A cocktail','AT cocktail'},'Colors',[0 0 1;1 0 0])