{ config, pkgs, ... }:

{
  system.activationScripts.diff = {
    supportsDryActivation = true;

    text = ''
      if [ -e /run/current-system ]; then
        echo "--- package changes"

        ${pkgs.nvd}/bin/nvd \
          --nix-bin-dir=${config.nix.package}/bin \
          diff /run/current-system "$systemConfig"

        echo "---"
      fi
    '';
  };
}
