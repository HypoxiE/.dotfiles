{pkgs, ...}: {
  home.packages = with pkgs; [
    ydotool
  ];
  systemd.user.services.ydotoold = {
    Unit = {
      Description = "ydotool daemon (user)";
    };

    Service = {
      ExecStart = "${pkgs.ydotool}/bin/ydotoold";
      Restart = "always";
      RestartSec = 1;
    };

    Install = {
      WantedBy = ["default.target"];
    };
  };
}
