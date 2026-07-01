#!/bin/bash
#SBATCH --time 24:00:0
#SBATCH --partition=snn
#SBATCH --array [1-3]
#SBATCH --mem=16G


echo "$SLURM_JOB_ID: Job $SLURM_ARRAY_TASK_ID of $SLURM_ARRAY_TASK_MAX in the array"
matlab -nodisplay -r "GDfun_GLM_main_SLevels(${SLURM_ARRAY_TASK_ID})"
