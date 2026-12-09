from pathlib import Path
import sys
import pytest
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "analysis"))
from analyze import assembly_metrics, mag_quality
DEMO = Path(__file__).resolve().parents[1] / "analysis" / "demo"

def test_assembly():
    m = assembly_metrics(DEMO / "assembly.fasta")
    assert (m["total_bp"], m["n50_bp"], m["l50"], m["contigs"]) == (2000, 1000, 1, 3)

def test_quality():
    d = mag_quality(DEMO / "quality_report.tsv")
    assert d.loc[d.selected, "Name"].tolist() == ["synthetic_A", "synthetic_B"]

def test_threshold():
    d = mag_quality(DEMO / "quality_report.tsv", 95, 6)
    assert set(d.loc[d.selected, "Name"]) == {"synthetic_A", "synthetic_D"}

@pytest.mark.parametrize("data", ["", "ACGT", ">empty\n", ">bad\nXYZ\n"])
def test_invalid_fasta(tmp_path, data):
    p = tmp_path / "bad.fa"
    p.write_text(data)
    with pytest.raises(ValueError):
        assembly_metrics(p)

@pytest.mark.parametrize("row", ["x\t101\t1", "x\tNaN\t1", "x\t90\t-1", "x\t90\t1\nx\t91\t2"])
def test_invalid_quality(tmp_path, row):
    p = tmp_path / "bad.tsv"
    p.write_text("Name\tCompleteness\tContamination\n" + row + "\n")
    with pytest.raises(ValueError):
        mag_quality(p)
