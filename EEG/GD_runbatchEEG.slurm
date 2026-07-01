#!/bin/bash
#SBATCH --time 24:00:0
#SBATCH --partition=snn
#SBATCH --array [1-12]
#SBATCH --mem=16G
#SBATCH -w cn28


echo "$SLURM_JOB_ID: Job $SLURM_ARRAY_TASK_ID of $SLURM_ARRAY_TASK_MAX in the array"
matlab -nodisplay -r "GDfun_EEG_main(${SLURM_ARRAY_TASK_ID})"
