"""
Golden Reference Generator for CANBus UVM Scoreboard
Evaluates the trained Software Random Forest (forest_structure.json)
on raw CAN frame test vectors (+ optional synthetic/corner-case frames)
and exports UVM-ready golden_vectors.txt.
"""

import argparse
import json
import random
from pathlib import Path
from typing import Dict, List


def eval_tree_json(node: Dict, features: Dict[str, float]) -> int:
    """Traverse a single decision tree from forest_structure.json."""
    while not node.get("leaf", False):
        feat_name = node["feature"]
        threshold = float(node["threshold"])
        if features[feat_name] <= threshold:
            node = node["left"]
        else:
            node = node["right"]
    return int(node["class"])


def evaluate_frame(
    ts_us: int,
    prev_ts_us: int | None,
    arb_id: int,
    dlc: int,
    data_bytes: List[int],
    dataset_label: int,
    trees: List[Dict],
) -> Dict:
    """Compute 6 CAN features and evaluate 21-tree SW Golden Reference."""
    if prev_ts_us is None or ts_us < prev_ts_us:
        time_delta_us = 0
    else:
        time_delta_us = ts_us - prev_ts_us

    dlc_clipped = min(max(dlc, 0), 8)
    valid_bytes = data_bytes[:dlc_clipped]
    first_byte = valid_bytes[0] if dlc_clipped > 0 else 0
    last_byte = valid_bytes[-1] if dlc_clipped > 0 else 0
    byte_sum = sum(valid_bytes)

    features = {
        "arb_id_dec": float(arb_id),
        "data_length": float(dlc_clipped),
        "first_byte": float(first_byte),
        "last_byte": float(last_byte),
        "byte_sum": float(byte_sum),
        "time_delta": float(time_delta_us) * 1e-6,
    }

    attack_votes = sum(eval_tree_json(t["structure"], features) for t in trees)
    normal_votes = len(trees) - attack_votes
    is_attack = 1 if attack_votes > (len(trees) // 2) else 0

    return {
        "ts_us": ts_us & 0xFFFFFFFF,
        "arb_id": arb_id & 0x7FF,
        "dlc": dlc_clipped,
        "bytes": [b & 0xFF for b in data_bytes],
        "exp_is_attack": is_attack,
        "exp_attack_votes": attack_votes,
        "exp_normal_votes": normal_votes,
        "dataset_label": dataset_label,
    }


def parse_vector_file(txt_path: Path, trees: List[Dict]) -> tuple[List[Dict], int]:
    """Parse test_vector_*.txt and compute SW golden reference predictions."""
    records: List[Dict] = []
    prev_ts_us = None
    base_ts_sec = None

    for raw_line in txt_path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        parts = [p.strip() for p in line.split(",")]
        if len(parts) < 12:
            continue

        ts_sec = float(parts[0])
        if base_ts_sec is None:
            base_ts_sec = ts_sec
        ts_us = int(round((ts_sec - base_ts_sec) * 1_000_000.0)) & 0xFFFFFFFF

        arb_id = int(parts[1], 16) & 0x7FF
        dlc = min(int(parts[2]), 8)
        data_bytes = [int(parts[3 + i], 16) & 0xFF for i in range(8)]
        label_str = parts[11].upper()
        dataset_label = 1 if label_str in {"T", "1", "ATTACK"} else 0

        rec = evaluate_frame(ts_us, prev_ts_us, arb_id, dlc, data_bytes, dataset_label, trees)
        prev_ts_us = ts_us
        records.append(rec)

    return records, (prev_ts_us or 0)


def generate_extra_frames(
    num_frames: int,
    start_ts_us: int,
    trees: List[Dict],
    seed: int = 42,
) -> List[Dict]:
    """Generate diverse CAN frames (normal, DoS, Fuzzy, Gear/RPM, DLC 0..8) for UVM stress."""
    rng = random.Random(seed)
    records: List[Dict] = []
    prev_ts_us = start_ts_us

    normal_ids = [0x0F1, 0x199, 0x1C7, 0x1EB, 0x1FE, 0x34A, 0x34C, 0x362, 0x0C7]
    attack_ids = [0x000, 0x0AA, 0x0C9, 0x212, 0x2E2, 0x3E9, 0x43F]

    for idx in range(num_frames):
        mode = idx % 4
        if idx == 0:
            # Ensure DLC=3 Normal corner case is covered
            delta_us = 2000
            arb_id = 0x43F
            dlc = 3
            data_bytes = [0x00, 0x40, 0x60, 0, 0, 0, 0, 0]
            ds_lbl = 0
        elif mode == 0:
            # Normal-like traffic (include DLC 3, 7 so Normal covers all reachable DLCs)
            delta_us = rng.randint(500, 3500)
            arb_id = rng.choice(normal_ids + [0x43F])
            dlc = rng.choice([0, 3, 4, 5, 6, 7, 8])
            data_bytes = [rng.randint(0, 255) for _ in range(8)]
            ds_lbl = 0
        elif mode == 1:
            # DoS-like flood (ID 0x000, short delta)
            delta_us = rng.randint(10, 120)
            arb_id = 0x000
            dlc = 8
            data_bytes = [0] * 8
            ds_lbl = 1
        elif mode == 2:
            # Fuzzy / spoofed ID
            delta_us = rng.randint(20, 800)
            arb_id = rng.randint(0, 0x7FF)
            dlc = rng.randint(0, 8)
            data_bytes = [rng.randint(0, 255) for _ in range(8)]
            ds_lbl = 1
        else:
            # Targeted attack IDs & edge DLCs
            delta_us = rng.randint(50, 1500)
            arb_id = rng.choice(attack_ids)
            dlc = rng.randint(1, 8)
            data_bytes = [rng.randint(0, 255) for _ in range(8)]
            ds_lbl = 1

        ts_us = (prev_ts_us + delta_us) & 0xFFFFFFFF
        rec = evaluate_frame(ts_us, prev_ts_us, arb_id, dlc, data_bytes, ds_lbl, trees)
        prev_ts_us = ts_us
        records.append(rec)

    return records


def main() -> None:
    script_dir = Path(__file__).resolve().parent
    repo_root = script_dir.parents[2]
    default_forest = repo_root / "RandomForest" / "SW" / "post_train" / "forest_structure.json"
    default_vec_dir = repo_root / "full_flow" / "CANBus_rtl" / "src"
    default_out = script_dir / "golden_vectors.txt"

    parser = argparse.ArgumentParser(description="Generate SW Golden Reference vectors for UVM")
    parser.add_argument("--forest-json", type=Path, default=default_forest)
    parser.add_argument("--vec-dir", type=Path, default=default_vec_dir)
    parser.add_argument("--out", type=Path, default=default_out)
    parser.add_argument("--num-random", type=int, default=450,
                        help="Number of extra diverse CAN frames to append after dataset vectors")
    args = parser.parse_args()

    forest_data = json.loads(args.forest_json.read_text(encoding="utf-8"))
    trees = forest_data["trees"]
    print(f"[GoldenRef] Loaded {len(trees)} trees from {args.forest_json}")

    vec_files = sorted(args.vec_dir.glob("test_vector_*.txt"))
    if not vec_files:
        raise FileNotFoundError(f"No test_vector_*.txt found in {args.vec_dir}")

    all_records: List[Dict] = []
    last_ts = 0
    for vf in vec_files:
        recs, last_ts = parse_vector_file(vf, trees)
        all_records.extend(recs)
        matches = sum(1 for r in recs if r["exp_is_attack"] == r["dataset_label"])
        print(f"  - {vf.name}: {len(recs)} frames (SW vs dataset label match: {matches}/{len(recs)})")

    if args.num_random > 0:
        extra = generate_extra_frames(args.num_random, last_ts, trees)
        all_records.extend(extra)
        atk_cnt = sum(1 for r in extra if r["exp_is_attack"] == 1)
        print(f"  - synthetic_stress: {len(extra)} frames (SW Attack={atk_cnt}, Normal={len(extra)-atk_cnt})")

    lines = [
        "# ts_us(dec) arb_id(hex) dlc(dec) b0..b7(hex) exp_is_attack exp_attack_votes exp_normal_votes dataset_label"
    ]
    for r in all_records:
        b_str = " ".join(f"{b:02X}" for b in r["bytes"])
        lines.append(
            f"{r['ts_us']} {r['arb_id']:03X} {r['dlc']} {b_str} "
            f"{r['exp_is_attack']} {r['exp_attack_votes']} {r['exp_normal_votes']} {r['dataset_label']}"
        )

    args.out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"[GoldenRef] Wrote {len(all_records)} golden vectors to {args.out}")


if __name__ == "__main__":
    main()
