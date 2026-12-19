{pkgs, ...}: {
  programs.zen-browser = {
    enable = true;
    policies = {
      DisableTelemetry = true;
      DisableFirefoxAccounts = true;
      DisableAccounts = true;
      PasswordManagerEnabled = false;
      OfferToSaveLogins = false;

      Preferences = {
        "browser.tabs.closeWindowWithLastTab" = {
          Value = false;
          Status = "locked";
        };
        "browser.newtabpage.activity-stream.default.sites" = {
          Value = "";
          Status = "locked";
        };
        "browser.startup.page" = {
          Value = 3;
          Status = "locked";
        };
        "browser.aboutwelcome.enabled" = {
          Value = false;
          Status = "locked";
        };
        "zen.welcome-screen.seen" = {
          Value = true;
          Status = "locked";
        };
        "zen.welcome-screen.completed" = {
          Value = true;
          Status = "locked";
        };
        "zen.welcome-screen.enabled" = {
          Value = false;
          Status = "locked";
        };
      };
      ExtensionSettings = {
        "*".installation_mode = "blocked";
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
        "simple-translate@sienori" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/simple-translate/latest.xpi";
          installation_mode = "force_installed";
        };
        "jid0-bnmfwWw2w2w4e4edvcdDbnMhdVg@jetpack" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/tab-reloader/latest.xpi";
          installation_mode = "force_installed";
        };
        "keepassxc-browser@keepassxc.org" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/keepassxc-browser/latest.xpi";
          installation_mode = "force_installed";
        };
        "webextension@metamask.io" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ether-metamask/latest.xpi";
          installation_mode = "force_installed";
        };
      };
      Permissions = {
        Camera = {
          Default = "block";
        };

        Microphone = {
          Default = "block";
        };

        Notifications = {
          Default = "block";
        };

        Location = {
          Default = "block";
        };
      };
    };
    profiles = {
      default = {
        isDefault = true;
        id = 0;
        name = "default";

        settings = {
          "zen.view.compact.enable" = true;
        };
        containersForce = true;
        containers = {
          Personal = {
            id = 1;
            color = "green";
            icon = "fingerprint";
          };
          University = {
            id = 2;
            color = "blue";
            icon = "briefcase";
          };
        };
        spaces = {
          Personal = {
            id = "1";
            container = 1;
          };

          University = {
            id = "2";
            container = 2;
          };
        };
      };
    };
    nativeMessagingHosts = [
      pkgs.keepassxc
    ];
  };
}
