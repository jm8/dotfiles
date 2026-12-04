import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from name_colors import apply_name_colors  # noqa: E402


def on_set_user_var(boss, window, data):
    if data["key"] == "name":
        apply_name_colors(window, data["value"] or "")
