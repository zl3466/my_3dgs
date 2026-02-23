#!/bin/bash
# Run metrics.py for all streets. Run from gaussian-splatting repo root.
# Requires test/ours_*/renders and test/ours_*/gt to exist (run render_all_streets.sh first).

MODEL_BASE="/media/zl3466/新加卷1/dataset/lio_ours/streets_3dgs"
STREETS=(1 2 3 4 5 6 7 8 9 10 11)

model_paths=()
for street_num in "${STREETS[@]}"; do
    street_name="street_${street_num}"
    path="${MODEL_BASE}/${street_name}/output"
    if [ -d "${path}/test" ]; then
        model_paths+=("${path}")
    else
        echo "Skipping ${street_name}: no test/ dir at ${path}"
    fi
done

if [ ${#model_paths[@]} -eq 0 ]; then
    echo "No model paths found. Run render_all_streets.sh first."
    exit 1
fi

echo "Computing metrics for ${#model_paths[@]} streets..."
python metrics.py -m "${model_paths[@]}"
echo "Done."
