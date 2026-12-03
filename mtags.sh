#!/bin/bash
#SBATCH --job-name=mtags
#SBATCH --time=48:00:00
#SBATCH --partition=public-cpu
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --mail-type=ALL
#SBATCH --mail-user=eda.ozsan@supsi.ch
#SBATCH --output=/home/users/o/ozsan5/projects/funaction/mtags/logs/%x-%j-%A_%a.out

set -euo pipefail

export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}

module load Miniconda3/4.9.2
source activate mtags

FILES=(/home/users/o/ozsan5/projects/funaction/renamed_data/*_R1.fastq.gz)

R1=${FILES[$SLURM_ARRAY_TASK_ID]}

BASENAME=$(basename "$R1" "_FUNACTION_R1.fastq.gz")

R2=/home/users/o/ozsan5/projects/funaction/renamed_data/${BASENAME}_FUNACTION_R2.fastq.gz

echo "Job ID: $SLURM_JOB_ID"
echo "Node: $SLURM_NODELIST"
echo "Sample: $BASENAME"
echo "Started: $(date)"

RESULTDIR=/home/users/o/ozsan5/projects/funaction/mtags/results
INTERDIR=/home/users/o/ozsan5/projects/funaction/mtags/intermediates

if [ -f "${RESULTDIR}/${BASENAME}.otu.tsv" ]; then
    echo "${BASENAME} already processed, skipping."
    exit 0
fi

mtags profile \
-f "$R1" \
-r "$R2" \
-o /home/users/o/ozsan5/projects/funaction/mtags/results \
-n "$BASENAME" \
-t ${SLURM_CPUS_PER_TASK}

mkdir -p /home/users/o/ozsan5/projects/funaction/mtags/intermediates/${BASENAME}

mv /home/users/o/ozsan5/projects/funaction/mtags/results/${BASENAME}*.m8 \
   /home/users/o/ozsan5/projects/funaction/mtags/intermediates/${BASENAME}/ 2>/dev/null || true

mv /home/users/o/ozsan5/projects/funaction/mtags/results/${BASENAME}*.fasta \
   /home/users/o/ozsan5/projects/funaction/mtags/intermediates/${BASENAME}/ 2>/dev/null || true

mv /home/users/o/ozsan5/projects/funaction/mtags/results/${BASENAME}.bins \
   /home/users/o/ozsan5/projects/funaction/mtags/intermediates/${BASENAME}/ 2>/dev/null || true

echo "Finished: $(date)"
