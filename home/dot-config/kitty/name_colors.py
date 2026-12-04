"""Shared helpers for named terminals (used by the kitten and the watcher)."""

NAMED_BACKGROUNDS = (
    "#3b2431",  # red
    "#233a2b",  # green
    "#22304d",  # blue
    "#33244d",  # purple
    "#3d3122",  # orange
    "#203a3c",  # teal
)


def background_for(name: str) -> str:
    h = 0
    for b in name.encode():
        h = (h * 31 + b) % 2147483647
    return NAMED_BACKGROUNDS[h % len(NAMED_BACKGROUNDS)]


def apply_name_colors(window, name):
    from kitty.colors import patch_colors
    from kitty.fast_data_types import get_options

    bg = background_for(name) if name else get_options().background.as_sharp
    patch_colors({"background": int(bg[1:], 16)}, windows=[window])
