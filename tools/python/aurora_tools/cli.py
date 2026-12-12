from __future__ import annotations

import argparse
from pathlib import Path

from aurora_tools.validation import validate_data_tree
from aurora_tools.sprite_validation import validate_sprite_tree


def _build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="aurora-tools",
        description="Ferramentas de qualidade do Projeto Aurora.",
    )
    subcommands = parser.add_subparsers(dest="command", required=True)

    validate = subcommands.add_parser(
        "validate-data",
        help="Valida contratos JSON orientados a dados.",
    )
    validate.add_argument(
        "--root",
        type=Path,
        default=Path.cwd(),
        help="Raiz do repositório (padrão: diretório atual).",
    )
    sprites = subcommands.add_parser(
        "validate-sprites",
        help="Valida manifestos e spritesheets PNG.",
    )
    sprites.add_argument("--root", type=Path, default=Path.cwd())
    return parser


def main(argv: list[str] | None = None) -> int:
    args = _build_parser().parse_args(argv)
    if args.command == "validate-data":
        issues = validate_data_tree(args.root / "data")
        if issues:
            for issue in issues:
                print(issue.format())
            print(f"Validação falhou: {len(issues)} problema(s).")
            return 1
        print("Validação de dados: OK")
        return 0
    if args.command == "validate-sprites":
        issues = validate_sprite_tree(args.root / "assets")
        if issues:
            for issue in issues:
                print(issue.format())
            print(f"Validação de sprites falhou: {len(issues)} problema(s).")
            return 1
        print("Validação de sprites: OK")
        return 0
    return 2

