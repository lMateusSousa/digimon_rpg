from pathlib import Path
import tempfile
import unittest

from aurora_tools.validation import validate_data_tree, validate_record


class RecordValidationTest(unittest.TestCase):
    def test_accepts_versioned_record_with_stable_id(self) -> None:
        issues = validate_record(
            {"schema_version": 1, "type": "technical_fixture", "id": "fixture_one"}
        )
        self.assertEqual([], issues)

    def test_rejects_missing_and_unstable_fields(self) -> None:
        issues = validate_record({"schema_version": 0, "type": "Bad Type", "id": "42"})
        self.assertEqual(3, len(issues))

    def test_reports_invalid_json_file(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            data_root = Path(directory)
            (data_root / "broken.json").write_text("{", encoding="utf-8")
            issues = validate_data_tree(data_root)
        self.assertEqual(1, len(issues))
        self.assertIn("JSON inválido", issues[0].message)


if __name__ == "__main__":
    unittest.main()

