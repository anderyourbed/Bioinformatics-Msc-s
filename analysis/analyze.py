"""Assembly and MAG quality reporting for a single metagenomic sample."""
import argparse
from pathlib import Path
import numpy as np
import pandas as pd

def assembly_metrics(path):
    lengths = []
    length = None
    with open(path) as handle:
        for line in handle:
            line = line.strip()
            if not line:
                continue
            if line.startswith(">"):
                if length is not None:
                    lengths.append(length)
                length = 0
            else:
                if length is None or any(c not in "ACGTRYSWKMBDHVN" for c in line.upper()):
                    raise ValueError("Invalid DNA FASTA")
                length += len(line)
    if length is not None:
        lengths.append(length)
    if not lengths or min(lengths) <= 0:
        raise ValueError("FASTA must contain nonempty sequences")
    a = np.sort(np.array(lengths, dtype=np.int64))[::-1]
    total = int(a.sum())
    idx = int(np.searchsorted(np.cumsum(a), (total + 1) // 2))
    return {"contigs": len(a), "total_bp": total, "largest_bp": int(a[0]),
            "mean_bp": float(a.mean()), "median_bp": float(np.median(a)),
            "n50_bp": int(a[idx]), "l50": idx + 1}

def mag_quality(path, min_completeness=90, max_contamination=5):
    if not (0 <= min_completeness <= 100 and 0 <= max_contamination <= 100):
        raise ValueError("Thresholds must be between 0 and 100")
    df = pd.read_csv(path, sep="\t")
    required = ["Name", "Completeness", "Contamination"]
    if not set(required).issubset(df.columns) or df.empty:
        raise ValueError("Expected nonempty CheckM2 table with Name, Completeness, Contamination")
    if df.Name.isna().any() or df.Name.duplicated().any():
        raise ValueError("MAG names must be unique and nonmissing")
    for col in required[1:]:
        df[col] = pd.to_numeric(df[col], errors="raise")
        if not np.isfinite(df[col]).all() or not df[col].between(0, 100).all():
            raise ValueError(f"Invalid percentage: {col}")
    df["selected"] = (df.Completeness >= min_completeness) & (df.Contamination < max_contamination)
    df["quality_score"] = df.Completeness - 5 * df.Contamination
    return df.sort_values(["selected", "quality_score", "Name"], ascending=[False, False, True])

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--assembly", required=True, type=Path)
    p.add_argument("--checkm2", required=True, type=Path)
    p.add_argument("--outdir", required=True, type=Path)
    p.add_argument("--min-completeness", type=float, default=90)
    p.add_argument("--max-contamination", type=float, default=5)
    p.add_argument("--synthetic", action="store_true", help="Label demonstration data")
    args = p.parse_args()
    metrics = assembly_metrics(args.assembly)
    mags = mag_quality(args.checkm2, args.min_completeness, args.max_contamination)
    args.outdir.mkdir(parents=True, exist_ok=False)
    pd.DataFrame([metrics]).to_csv(args.outdir / "assembly_metrics.tsv", sep="\t", index=False)
    mags.to_csv(args.outdir / "mag_quality.tsv", sep="\t", index=False)
    mags.loc[mags.selected, ["Name"]].to_csv(args.outdir / "selected_mags.tsv", sep="\t", index=False)
    report = ["# Metagenomics summary", "", "Data: " + ("SYNTHETIC DEMONSTRATION" if args.synthetic else "User-supplied; provenance not verified"), "", "## Assembly"]
    report += [f"- {k}: {v}" for k,v in metrics.items()]
    report += ["", "## MAG quality", f"- Total: {len(mags)}", f"- Selected: {int(mags.selected.sum())}", f"- Completeness >= {args.min_completeness}%; contamination < {args.max_contamination}%", "", "Selection is a numerical screen, not MIMAG high-quality certification. N50 does not measure assembly accuracy."]
    (args.outdir / "report.md").write_text("\n".join(report) + "\n")

if __name__ == "__main__":
    main()
