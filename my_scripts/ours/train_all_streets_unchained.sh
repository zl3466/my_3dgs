#!/bin/bash
# Train sequentially for multiple streets. Each street starts only after the previous finishes.

ROOT="/media/zl3466/新加卷1/dataset/3dgs"
DATASET="streets_unchained"
INPUT_DIR="${ROOT}/input/${DATASET}"
OUTPUT_DIR="${ROOT}/output/${DATASET}"
# Edit this list to include the street numbers you want (e.g. 1 2 3 4 5)
STREETS=(1 2 3 4 5 6 7 8 9 10 11)
MAX_ITER=50000

for street_num in "${STREETS[@]}"; do
    street_name="street_${street_num}"
    source_path="${INPUT_DIR}/${street_name}"
    model_path="${OUTPUT_DIR}/${street_name}"

    if [ -f "${model_path}/point_cloud/iteration_${MAX_ITER}/point_cloud.ply" ]; then
        echo "Skipping ${street_name}: iteration ${MAX_ITER} output already exists"
        continue
    fi

    echo "=========================================="
    echo "Starting training for ${street_name}"
    echo "=========================================="

    python train.py \
        -s "${source_path}" \
        -m "${model_path}" \
        -i . \
        -r 960 \
        --eval \
        --optimizer_type default \
        --iterations 50000 \
        --test_iterations 5000 10000 15000 20000 25000 30000 35000 40000 45000 50000 \
        --save_iterations 10000 25000 50000 \
        --checkpoint_iterations 10000 25000 50000

    exit_code=$?
    if [ $exit_code -ne 0 ]; then
        echo "Training failed for ${street_name} with exit code ${exit_code}. Stopping."
        exit $exit_code
    fi

    echo "Finished ${street_name}. Moving to next..."
done

echo "All streets completed successfully."
