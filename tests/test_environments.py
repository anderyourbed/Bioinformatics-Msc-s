"""Check environment manifests and command coverage without installing tools."""
import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
COMMANDS = {
    "filtlong": "filtlong", "NanoStat": "nanostat", "flye": "flye",
    "minimap2": "minimap2", "samtools": "samtools", "metabat2": "metabat2",
    "jgi_summarize_bam_contig_depths": "metabat2", "DAS_Tool": "das_tool",
    "Fasta_to_Contig2Bin.sh": "das_tool", "chopper": "chopper",
    "raven": "raven-assembler", "racon": "racon", "concoct": "concoct",
    "cut_up_fasta.py": "concoct", "concoct_coverage_table.py": "concoct",
    "merge_cutup_clustering.py": "concoct", "extract_fasta_bins.py": "concoct",
    "metaquast.py": "quast", "checkm2": "checkm2", "kraken2": "kraken2",
    "bakta": "bakta", "busco": "busco", "gtdbtk": "gtdbtk", "prokka": "prokka",
}

class Environments(unittest.TestCase):
    def test_manifests(self):
        for spec in (ROOT / "environments").glob("*.yml"):
            data = spec.read_text()
            self.assertIn("name: " + spec.stem + "\n", data)
            self.assertIn("channels:\n  - conda-forge\n  - bioconda\n  - nodefaults", data)
            self.assertTrue(data.split("dependencies:\n")[1].strip())

    def test_command_coverage(self):
        seen = set()
        for script in ("pipeline.sh", "benchmark.sh"):
            active = None
            for line in (ROOT / "scripts" / script).read_text().splitlines():
                line = line.strip()
                if line.startswith("#"):
                    continue
                match = re.match(r"conda activate (\w+)$", line)
                if match:
                    active = match[1]
                    self.assertTrue((ROOT / "environments" / (active + ".yml")).is_file())
                for cmd, package in COMMANDS.items():
                    if re.search(r"(?:^|\|\s*)" + re.escape(cmd) + r"\s", line):
                        seen.add(cmd)
                        self.assertIsNotNone(active)
                        data = (ROOT / "environments" / (active + ".yml")).read_text()
                        self.assertIn("  - " + package + "\n", data, (script, cmd, active))
        self.assertEqual(seen, set(COMMANDS))

if __name__ == "__main__":
    unittest.main()
