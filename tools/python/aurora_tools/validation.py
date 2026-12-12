from __future__ import annotations

from dataclasses import dataclass
import json
from pathlib import Path
import re
from typing import Any


ID_PATTERN = re.compile(r"^[a-z][a-z0-9_]*$")


@dataclass(frozen=True, slots=True)
class ValidationIssue:
    path: Path
    message: str

    def format(self) -> str:
        return f"{self.path}: {self.message}"


def validate_record(record: Any, path: Path = Path("<memory>")) -> list[ValidationIssue]:
    issues: list[ValidationIssue] = []
    if not isinstance(record, dict):
        return [ValidationIssue(path, "o documento deve ser um objeto JSON")]

    schema_version = record.get("schema_version")
    if not isinstance(schema_version, int) or isinstance(schema_version, bool) or schema_version < 1:
        issues.append(ValidationIssue(path, "schema_version deve ser um inteiro positivo"))

    record_type = record.get("type")
    if not isinstance(record_type, str) or not ID_PATTERN.fullmatch(record_type):
        issues.append(ValidationIssue(path, "type deve usar lower_snake_case"))

    record_id = record.get("id")
    if not isinstance(record_id, str) or not ID_PATTERN.fullmatch(record_id):
        issues.append(ValidationIssue(path, "id deve usar lower_snake_case estável"))

    return issues


def validate_data_tree(data_root: Path) -> list[ValidationIssue]:
    issues: list[ValidationIssue] = []
    if not data_root.is_dir():
        return [ValidationIssue(data_root, "diretório de dados não encontrado")]

    for path in sorted(data_root.rglob("*.json")):
        if "schemas" in path.parts:
            continue
        try:
            record = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as error:
            issues.append(ValidationIssue(path, f"JSON inválido: {error}"))
            continue
        issues.extend(validate_record(record, path))
    return issues

