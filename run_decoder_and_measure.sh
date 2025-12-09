#!/bin/bash

# --- Configurable parameters ---
DATASET=${1:-graph.pkl}
N_TRIALS=${2:-10}
NODE_ANCHORED=${3:-true}   # set "true" or "false"
OUT_PATH="results/patterns_all_instances.pkl"
GRAPH_TYPE=${4:-directed}
MIN_SIZE=${5:-3}
MAX_SIZE=${6:-8}
SEARCH_STRATEGY=${7:-greedy}

# --- Ensure results directories exist ---
mkdir -p results plots/cluster

# --- Run decoder with /usr/bin/time to get runtime & memory ---
echo "Running decoder..."
/usr/bin/time -f "RUNTIME=%e\nMEMORY=%M" docker run --rm \
  -v $PWD:/app \
  -e PYTHONUNBUFFERED=1 \
  decoder-image:latest \
  bash -c "\
    python -m subgraph_mining.decoder \
      --dataset=${DATASET} \
      --n_trials=${N_TRIALS} \
      --out_path=${OUT_PATH} \
      --graph_type=${GRAPH_TYPE} \
      --min_pattern_size=${MIN_SIZE} \
      --max_pattern_size=${MAX_SIZE} \
      --search_strategy=${SEARCH_STRATEGY} \
      $( [ "$NODE_ANCHORED" = "true" ] && echo '--node_anchored' ) \
  " 2> decoder_time_mem.txt

# --- Extract runtime and memory ---
RUNTIME=$(grep RUNTIME decoder_time_mem.txt | cut -d'=' -f2)
MEMORY=$(grep MEMORY decoder_time_mem.txt | cut -d'=' -f2)

# --- Analyze motif results ---
python3 - <<EOF
import pickle

DATASET = "${DATASET}"
OUT_PATH = "${OUT_PATH}"
RUNTIME = ${RUNTIME}
PEAK_MEM = ${MEMORY}

# Load patterns
with open(OUT_PATH, "rb") as f:
    patterns = pickle.load(f)

total_motifs = len(patterns)
unique_types = len(set(type(p) for p in patterns))

# Count patterns by size
sizes = {}
for p in patterns:
    sizes[len(p.nodes)] = sizes.get(len(p.nodes), 0) + 1

# Print summary
print("\n--- Experiment Summary ---")
print(f"Dataset: {DATASET}")
print(f"Runtime (s): {RUNTIME}")
print(f"Peak Memory (MB): {PEAK_MEM}")
print(f"Total motifs found: {total_motifs}")
print(f"Unique motif types: {unique_types}")
print(f"Pattern counts by size: {sizes}")
print("--------------------------\n")
EOF
