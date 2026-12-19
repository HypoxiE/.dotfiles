{
  spicetify-nix,
  pkgs,
  ...
}: let
  spicetify = spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in {
  programs.spicetify = {
    enable = true;
    #theme = spicePkgs.themes.catppuccin;
    enabledExtensions = with spicetify.extensions; [
      adblock
      hidePodcasts
    ];
  };
}
