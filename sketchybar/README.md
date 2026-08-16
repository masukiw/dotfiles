# SketchyBar

This package includes the SketchyBar configuration, app-icon mapping, and the
font required by the workspace strip. It uses a locally built AeroSpace plugin
for event-driven workspace updates.

After stowing `aerospace` and `sketchybar`, build the plugin:

```bash
git clone https://github.com/xiamaz/sketchybar-aerospace-plugin.git \
  ~/.local/share/sketchybar-aerospace-plugin
git -C ~/.local/share/sketchybar-aerospace-plugin checkout 3e19a06bfb631b9a819f0a6ffc9e00a873003787
git -C ~/.local/share/sketchybar-aerospace-plugin apply \
  ~/.config/sketchybar/plugins/aerospace_plugin.patch
cargo build --release --manifest-path ~/.local/share/sketchybar-aerospace-plugin/Cargo.toml
sketchybar --reload
```

The plugin requires AeroSpace 0.21 or later. It uses AeroSpace's internal
socket protocol, so update the plugin together with AeroSpace when necessary.
