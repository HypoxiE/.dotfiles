{...}: {
  services.udiskie = {
    enable = true;
    settings = {
      device_config = [
        {
          id_uuid = "4d175447-f05f-47b8-9453-e67685571393";
          ignore = true;
        }
      ];
      # mount_options = [
      #   {
      #     options = ["sync"];
      #   }
      # ];
    };
  };
}
