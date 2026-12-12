from __future__ import annotations

import json
from pathlib import Path
import struct
from typing import Any

from aurora_tools.validation import ID_PATTERN, ValidationIssue


PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


def read_png_info(path: Path) -> tuple[int, int, bool]:
    data = path.read_bytes()
    if not data.startswith(PNG_SIGNATURE):
        raise ValueError("arquivo não possui assinatura PNG")
    offset = len(PNG_SIGNATURE)
    width = height = color_type = None
    has_transparency_chunk = False
    while offset + 12 <= len(data):
        length = struct.unpack(">I", data[offset : offset + 4])[0]
        chunk_type = data[offset + 4 : offset + 8]
        chunk_data = data[offset + 8 : offset + 8 + length]
        if chunk_type == b"IHDR":
            if len(chunk_data) != 13:
                raise ValueError("IHDR inválido")
            width, height = struct.unpack(">II", chunk_data[:8])
            color_type = chunk_data[9]
        elif chunk_type == b"tRNS":
            has_transparency_chunk = True
        elif chunk_type == b"IEND":
            break
        offset += 12 + length
    if width is None or height is None or color_type is None:
        raise ValueError("PNG sem IHDR")
    has_alpha = color_type in {4, 6} or (color_type == 3 and has_transparency_chunk)
    return width, height, has_alpha


def validate_sprite_manifest(path: Path) -> list[ValidationIssue]:
    issues: list[ValidationIssue] = []
    try:
        manifest: Any = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as error:
        return [ValidationIssue(path, f"manifesto inválido: {error}")]
    if not isinstance(manifest, dict):
        return [ValidationIssue(path, "manifesto deve ser um objeto JSON")]
    sprite_id = manifest.get("id")
    if not isinstance(sprite_id, str) or not ID_PATTERN.fullmatch(sprite_id):
        issues.append(ValidationIssue(path, "id deve usar lower_snake_case estável"))
    image_name = manifest.get("image")
    if not isinstance(image_name, str) or not image_name.lower().endswith(".png"):
        issues.append(ValidationIssue(path, "image deve apontar para um PNG relativo"))
        return issues
    image_path = path.parent / image_name
    if not image_path.is_file():
        issues.append(ValidationIssue(image_path, "imagem do manifesto não encontrada"))
        return issues
    frame_width = manifest.get("frame_width")
    frame_height = manifest.get("frame_height")
    if not isinstance(frame_width, int) or isinstance(frame_width, bool) or frame_width <= 0:
        issues.append(ValidationIssue(path, "frame_width deve ser inteiro positivo"))
    if not isinstance(frame_height, int) or isinstance(frame_height, bool) or frame_height <= 0:
        issues.append(ValidationIssue(path, "frame_height deve ser inteiro positivo"))
    if issues:
        return issues
    try:
        width, height, has_alpha = read_png_info(image_path)
    except (OSError, ValueError, struct.error) as error:
        return [ValidationIssue(image_path, f"PNG inválido: {error}")]
    if not has_alpha:
        issues.append(ValidationIssue(image_path, "spritesheet deve preservar transparência"))
    if width % frame_width or height % frame_height:
        issues.append(ValidationIssue(path, "dimensões da imagem não são divisíveis pelo quadro"))
    frame_count = (width // frame_width) * (height // frame_height)
    animations = manifest.get("animations")
    if not isinstance(animations, dict) or not animations:
        issues.append(ValidationIssue(path, "animations deve ser um objeto não vazio"))
        return issues
    for animation_id, frames in animations.items():
        if not isinstance(animation_id, str) or not ID_PATTERN.fullmatch(animation_id):
            issues.append(ValidationIssue(path, "nome de animação deve usar lower_snake_case"))
        if not isinstance(frames, list) or not frames:
            issues.append(ValidationIssue(path, f"animação {animation_id!r} deve ter quadros"))
            continue
        for frame in frames:
            if not isinstance(frame, int) or isinstance(frame, bool) or not 0 <= frame < frame_count:
                issues.append(ValidationIssue(path, f"quadro inválido em {animation_id!r}: {frame!r}"))
    required = manifest.get("required_animations", [])
    if not isinstance(required, list) or any(not isinstance(value, str) for value in required):
        issues.append(ValidationIssue(path, "required_animations deve ser uma lista de textos"))
    else:
        for animation_id in required:
            if animation_id not in animations:
                issues.append(ValidationIssue(path, f"animação obrigatória ausente: {animation_id}"))
    return issues


def validate_sprite_tree(root: Path) -> list[ValidationIssue]:
    issues: list[ValidationIssue] = []
    if not root.is_dir():
        return [ValidationIssue(root, "diretório de assets não encontrado")]
    for path in sorted(root.rglob("*.sprite.json")):
        issues.extend(validate_sprite_manifest(path))
    return issues
