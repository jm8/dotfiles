"""CTRL+SHIFT+I: name this terminal (empty to clear).

The name is stored in the window's "name" user var, where `sendkeys` looks for
it; name_watcher.py then tints the background.
"""


def main(args):
    try:
        return input("Name this terminal (empty to clear): ").strip()
    except (EOFError, KeyboardInterrupt):
        return None


def handle_result(args, answer, target_window_id, boss):
    if answer is None:
        return
    w = boss.window_id_map.get(target_window_id)
    if w is None:
        return
    # Set it directly: this runs while the prompt overlay is closing, and
    # remote-control window matching trips over the half-closed overlay.
    w.set_user_var("name", answer or None)
