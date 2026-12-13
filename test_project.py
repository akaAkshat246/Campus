import csv
from pathlib import Path
import shutil
import tempfile
import unittest

from run import ROOT, merge


class Checks(unittest.TestCase):
    def test_reference(self):
        records = {r["ID"]: r for r in merge(ROOT / "data")}
        with (ROOT / "expected.csv").open("r", encoding="utf-8", newline="") as f:
            key = list(csv.DictReader(f))

        self.assertEqual(len(key), 20)
        self.assertEqual([records[row["ID"]]["Grade"] for row in key], [row["Expected"] for row in key])
        self.assertEqual([records[sid]["RankInClass"] for sid in ("S001", "S002", "S003")], [1, 1, 2])
        self.assertEqual([records[sid]["Low"] for sid in ("S002", "S003")], [1, 0])
        self.assertEqual(sum(r["Passed"] for r in records.values()), 47)
        self.assertEqual(sum(r["Low"] for r in records.values()), 20)

    def test_invalid(self):
        cases = [
            ("marks", "Python", ""),
            ("marks", "SQL", "101"),
            ("students", "ID", "S002"),
            ("attendance", "Held", "0"),
            ("attendance", "Present", "101"),
            ("attendance", "ID", "S999"),
        ]
        for file, field, value in cases:
            with self.subTest(field=field), tempfile.TemporaryDirectory() as tmp:
                tmp_dir = Path(tmp)
                for source in (ROOT / "data").glob("*.csv"):
                    shutil.copy(source, tmp_dir)
                target = tmp_dir / f"{file}.csv"
                with target.open("r", encoding="utf-8", newline="") as f:
                    reader = csv.DictReader(f)
                    fieldnames = reader.fieldnames
                    rows = list(reader)
                rows[0][field] = value
                with target.open("w", encoding="utf-8", newline="") as f:
                    writer = csv.DictWriter(f, fieldnames=fieldnames)
                    writer.writeheader()
                    writer.writerows(rows)
                with self.assertRaises(ValueError):
                    merge(tmp_dir)


if __name__ == "__main__":
    unittest.main()
