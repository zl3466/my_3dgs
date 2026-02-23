#!/bin/bash
# Render for each checkpoint on all streets. Run from gaussian-splatting repo root.

BASE_DIR="/media/zl3466/新加卷1/dataset/lio_ours/streets"
GAUSSIAN_DIR="/media/zl3466/新加卷1/dataset/lio_ours/streets_3dgs"
# Match the final iteration from training
ITERATIONS=(50000)
# Edit this list to match your streets
STREETS=(1 2 3 4 5 6 7 8 9 10 11)

for street_num in "${STREETS[@]}"; do
    street_name="street_${street_num}"
    source_path="${BASE_DIR}/${street_name}"
    model_path="${GAUSSIAN_DIR}/${street_name}/output"

    for iter in "${ITERATIONS[@]}"; do
        echo "=========================================="
        echo "Rendering ${street_name} @ iteration ${iter}"
        echo "=========================================="

        python render.py \
            -s "${source_path}" \
            -m "${model_path}" \
            --eval -i . \
            --iteration "${iter}"

        exit_code=$?
        if [ $exit_code -ne 0 ]; then
            echo "Render failed for ${street_name} iter ${iter} (exit ${exit_code}). Stopping."
            exit $exit_code
        fi
    done

    echo "Finished ${street_name}. Moving to next..."
done

echo "All renders completed successfully."
