"""Static data contract and outcome reachability. Does not execute Godot."""
import itertools
import json
from pathlib import Path
import unittest

DATA = json.loads((Path(__file__).resolve().parents[1] / "game/data/events.json").read_text(encoding="utf-8"))

class TestEvents(unittest.TestCase):
    def test_contract(self):
        self.assertEqual(DATA["version"], 1)
        self.assertEqual(DATA["periods"], ["dusk", "late_evening", "morning"])
        ids = [a["id"] for a in DATA["actions"]]
        self.assertEqual(len(ids), len(set(ids)))
        self.assertEqual(set(ids), {"inn.prepare", "maintenance.repair"})
        for a in DATA["actions"]:
            self.assertTrue(all(a[k] for k in ("character", "title", "line")))

    def test_reachability_model(self):
        ids = [a["id"] for a in DATA["actions"]]
        outcomes = set()
        for path in itertools.product(ids, repeat=2):
            ending = "inn" if path.count("inn.prepare") == 2 else "maintenance" if path.count("maintenance.repair") == 2 else "split"
            self.assertTrue(DATA["endings"][ending])
            outcomes.add(ending)
        self.assertEqual(outcomes, set(DATA["endings"]))

if __name__ == "__main__":
    unittest.main()
