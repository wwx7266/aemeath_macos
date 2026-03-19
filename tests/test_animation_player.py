from pathlib import Path

from ameath_ui.animation_player import AnimationPlayer


def test_animation_player_resolves_known_action(tmp_path: Path):
    resources_dir = tmp_path / "gifs"
    resources_dir.mkdir()
    (resources_dir / "move.gif").write_bytes(b"GIF89a")

    player = AnimationPlayer(resources_dir)

    assert player.resolve_action_path("move") == resources_dir / "move.gif"


def test_animation_player_falls_back_to_idle_for_unknown_action(tmp_path: Path):
    resources_dir = tmp_path / "gifs"
    resources_dir.mkdir()
    (resources_dir / "idle1.gif").write_bytes(b"GIF89a")

    player = AnimationPlayer(resources_dir)

    assert player.resolve_action_path("unknown") == resources_dir / "idle1.gif"
