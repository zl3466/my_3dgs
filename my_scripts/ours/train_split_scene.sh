#!/bin/bash
# Loop through all scene folders, train each street that has >50 images in street/images/
# Run from gaussian-splatting repo root.

ROOT="/media/zl3466/新加卷1/dataset/3dgs"
DATASET="streets_scene_split"
INPUT_DIR="${ROOT}/input/${DATASET}"
OUTPUT_DIR="${ROOT}/output/${DATASET}"
MIN_IMAGES=50
MAX_ITER=50000
IMAGE_DIR="images"  # Subfolder containing images under each street (use "." for street root)
STREETS=(4 6 7 10)  # Only train these streets; empty = train all

for scene_dir in "${INPUT_DIR}"/scene_*/; do
    [ -d "${scene_dir}" ] || continue
    scene_name=$(basename "${scene_dir}")

    for street_dir in "${scene_dir}"street_*/; do
        [ -d "${street_dir}" ] || continue
        street_name=$(basename "${street_dir}")
        street_num="${street_name#street_}"

        if [ ${#STREETS[@]} -gt 0 ]; then
            skip=1
            for s in "${STREETS[@]}"; do
                if [ "${street_num}" = "${s}" ]; then
                    skip=0
                    break
                fi
            done
            if [ ${skip} -eq 1 ]; then
                echo "Skipping ${scene_name}/${street_name}: not in STREETS list"
                continue
            fi
        fi

        if [ "${IMAGE_DIR}" = "." ]; then
            img_path="${street_dir}"
        else
            img_path="${street_dir}${IMAGE_DIR}/"
        fi

        if [ ! -d "${img_path}" ]; then
            echo "Skipping ${scene_name}/${street_name}: no ${IMAGE_DIR}/ folder"
            continue
        fi

        count=$(find "${img_path}" -maxdepth 1 -type f \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" \) 2>/dev/null | wc -l)
        if [ "${count}" -le "${MIN_IMAGES}" ]; then
            echo "Skipping ${scene_name}/${street_name}: ${count} images (need >${MIN_IMAGES})"
            continue
        fi

        source_path="${street_dir}"
        model_path="${OUTPUT_DIR}/${scene_name}/${street_name}"
        mkdir -p "$(dirname "${model_path}")"

        if [ -f "${model_path}/point_cloud/iteration_${MAX_ITER}/point_cloud.ply" ]; then
            echo "Skipping ${scene_name}/${street_name}: iteration ${MAX_ITER} output already exists"
            continue
        fi

        echo "=========================================="
        echo "Training ${scene_name}/${street_name} (${count} images)"
        echo "=========================================="

        python train.py \
            -s "${source_path}" \
            -m "${model_path}" \
            -i "${IMAGE_DIR}" \
            -r 960 \
            --eval \
            --optimizer_type default \
            --iterations 50000 \
            --test_iterations 5000 10000 15000 20000 25000 30000 35000 40000 45000 50000 \
            --save_iterations 10000 25000 50000 \
            --checkpoint_iterations 10000 25000 50000

        exit_code=$?
        if [ ${exit_code} -ne 0 ]; then
            echo "Training failed for ${scene_name}/${street_name} (exit ${exit_code}). Stopping."
            exit ${exit_code}
        fi

        echo "Finished ${scene_name}/${street_name}. Moving to next..."
    done
done

echo "All scenes completed successfully."
