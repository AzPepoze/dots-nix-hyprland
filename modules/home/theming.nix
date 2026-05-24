{ pkgs, lib, ... }: {
  home.sessionVariables = {
    QT_QPA_PLATFORMTHEME = "kde";
    XDG_CURRENT_DESKTOP = "Hyprland:KDE";
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };
  
  home.activation.patchIllogicalImpulse = lib.hm.dag.entryAfter ["writeBoundary"] ''
    target="$HOME/.config/quickshell/ii/scripts/colors/generate_colors_material.py"
    if [ -f "$target" ]; then
      if ! grep -q "material_colors.get('primary_paletteKeyColor'" "$target"; then
        sed -i "s/material_colors\['primary_paletteKeyColor'\]/material_colors.get('primary_paletteKeyColor', material_colors.get('primaryPaletteKeyColor'))/g" "$target"
      fi
    fi
  '';
}
