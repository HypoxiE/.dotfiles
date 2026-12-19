{...}: {
  services.emacs = {
    enable = true;
    client.enable = true;
  };
  programs.emacs = {
    enable = true;
    extraPackages = epkgs: [
      epkgs.doom-themes
      epkgs.use-package
      epkgs.editorconfig
      epkgs.orderless
      epkgs.vertico
      epkgs.yaml-mode
      epkgs.consult
      epkgs.marginalia
      epkgs.corfu

      epkgs.rust-mode
      epkgs.cargo
      epkgs.toml-mode
      epkgs.treesit-auto

      epkgs.nix-mode
      epkgs.apheleia
      epkgs.lsp-mode
      epkgs.lsp-ui
      epkgs.nix-ts-mode

      epkgs.typst-ts-mode
      epkgs.websocket
      epkgs.typst-preview

      epkgs.go-mode
    ];
  };
}
