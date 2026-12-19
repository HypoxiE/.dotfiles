{pkgs, ...}: {
  environment.variables = {
    EDITOR = "emacs";
    VISUAL = "emacs";
  };
  environment.systemPackages = with pkgs; [
    emacs
  ];
}
