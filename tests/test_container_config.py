import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]

class ContainerConfig(unittest.TestCase):
    def test_mapping(self):
        config = (ROOT / "conf/containers.config").read_text()
        mappings = dict(re.findall(r"withName: (\w+) \{ container = .*?/(\w+)\.sif", config))
        expected = {}
        for module in (ROOT / "modules").glob("*.nf"):
            code = module.read_text()
            name = re.search(r"process (\w+)", code)[1]
            env = re.search(r"environments/(\w+)\.yml", code)[1]
            expected[name] = env
            self.assertTrue((ROOT / "environments" / (env + ".yml")).is_file())
        self.assertEqual(len(expected), 10)
        self.assertEqual(mappings, expected)

if __name__ == "__main__":
    unittest.main()
