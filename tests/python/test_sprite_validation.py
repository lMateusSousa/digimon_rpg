from __future__ import annotations

import json
from pathlib import Path
import struct
import tempfile
import unittest
import zlib

from aurora_tools.sprite_validation import validate_sprite_manifest


def _chunk(kind: bytes, data: bytes) -> bytes:
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))


def _rgba_png(width: int, height: int) -> bytes:
    signature = b"\x89PNG\r\n\x1a\n"
    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    rows = b"".join(b"\x00" + b"\x00\x00\x00\x00" * width for _ in range(height))
    return signature + _chunk(b"IHDR", header) + _chunk(b"IDAT", zlib.compress(rows)) + _chunk(b"IEND", b"")


class SpriteValidationTest(unittest.TestCase):
    def test_accepts_transparent_divisible_sheet(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            (root / "sheet.png").write_bytes(_rgba_png(32, 16))
            manifest = root / "actor.sprite.json"
            manifest.write_text(json.dumps({
                "id": "technical_actor",
                "image": "sheet.png",
                "frame_width": 16,
                "frame_height": 16,
                "animations": {"idle": [0], "walk": [0, 1]},
                "required_animations": ["idle", "walk"],
            }), encoding="utf-8")
            self.assertEqual(validate_sprite_manifest(manifest), [])

    def test_rejects_out_of_range_frame(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            (root / "sheet.png").write_bytes(_rgba_png(16, 16))
            manifest = root / "actor.sprite.json"
            manifest.write_text(json.dumps({
                "id": "technical_actor",
                "image": "sheet.png",
                "frame_width": 16,
                "frame_height": 16,
                "animations": {"idle": [2]},
            }), encoding="utf-8")
            self.assertTrue(validate_sprite_manifest(manifest))
