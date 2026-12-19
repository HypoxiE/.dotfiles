{pkgs, ...}: {
  # programs.firefox = {
  #   enable = true;

  #   policies = {
  #     DisableTelemetry = true;
  #     DisableFirefoxAccounts = true;
  #     DisableAccounts = true;
  #     PasswordManagerEnabled = false;
  #     OfferToSaveLogins = false;

  #     Preferences = {
  #       "browser.tabs.closeWindowWithLastTab" = {
  #         Value = false;
  #         Status = "locked";
  #       };
  #       "browser.newtabpage.activity-stream.default.sites" = {
  #         Value = "";
  #         Status = "locked";
  #       };
  #       "browser.startup.page" = {
  #         Value = 3;
  #         Status = "locked";
  #       };
  #     };

  #     ExtensionSettings = {
  #       "*".installation_mode = "blocked";
  #       "uBlock0@raymondhill.net" = {
  #         install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
  #         installation_mode = "force_installed";
  #       };
  #       "simple-tab-groups@drive4ik" = {
  #         install_url = "https://addons.mozilla.org/firefox/downloads/latest/simple-tab-groups/latest.xpi";
  #         installation_mode = "force_installed";
  #       };
  #       "simple-translate@sienori" = {
  #         install_url = "https://addons.mozilla.org/firefox/downloads/latest/simple-translate/latest.xpi";
  #         installation_mode = "force_installed";
  #       };
  #       "jid0-bnmfwWw2w2w4e4edvcdDbnMhdVg@jetpack" = {
  #         install_url = "https://addons.mozilla.org/firefox/downloads/latest/tab-reloader/latest.xpi";
  #         installation_mode = "force_installed";
  #       };
  #       "keepassxc-browser@keepassxc.org" = {
  #         install_url = "https://addons.mozilla.org/firefox/downloads/latest/keepassxc-browser/latest.xpi";
  #         installation_mode = "force_installed";
  #       };
  #       "webextension@metamask.io" = {
  #         install_url = "https://addons.mozilla.org/firefox/downloads/latest/ether-metamask/latest.xpi";
  #         installation_mode = "force_installed";
  #       };
  #     };
  #   };
  #   profiles.default = {
  #     id = 0;
  #     name = "default";
  #     isDefault = true;
  #   };
  #   nativeMessagingHosts = [
  #     pkgs.keepassxc
  #   ];
  # };
}
