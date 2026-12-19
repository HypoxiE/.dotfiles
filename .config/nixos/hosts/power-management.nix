{...}: {
  services.acpid = {
    enable = true;
  };
  services.upower = {
    enable = true;
    criticalPowerAction = "Hibernate";
    usePercentageForPolicy = true;
    percentageCritical = 10;
    percentageAction = 5;
  };
  systemd.services.upower = {
    wantedBy = ["graphical.target"];
  };
  services.power-profiles-daemon.enable = true;
}
