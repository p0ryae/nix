{
  enable = true;
  settings = {
    "webgl.disabled" = false;
    "privacy.resistFingerprinting" = false;
    "privacy.clearOnShutdown.history" = false;
    "privacy.clearOnShutdown.cookies" = false;
    "network.cookie.lifetimePolicy" = 0;
  };
  policies = {
    ExtensionSettings = {
      "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
        installation_mode = "force_installed";
      };
    };
  };
  profiles.default = {
    name = "Default";
    search = {
      force = true;
      default = "g-us";
      privateDefault = "g-us";

      engines = {
        "g-us" = {
          urls = [
            {
              template = "https://www.google.com/search";
              params = [
                {
                  name = "q";
                  value = "{searchTerms}";
                }
              ];
            }
            {
              template = "https://www.google.com/complete/search";
              params = [
                {
                  name = "client";
                  value = "firefox";
                }
                {
                  name = "q";
                  value = "{searchTerms}";
                }
              ];
              type = "application/x-suggestions+json";
            }
          ];
          icon = "https://www.google.com/favicon.ico";
          definedAliases = [ "@g" ];
        };
      };
    };
    settings = {
      "extensions.activeThemeID" = "firefox-compact-dark@mozilla.org";

      "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
      "browser.search.suggest.enabled" = true;
      "browser.urlbar.suggest.searches" = true;
      # "browser.tabs.drawInTitlebar" = true;
      "svg.context-properties.content.enabled" = true;
      "general.autoScroll" = true;
      "ui.key.menuAccessKeyFocuses" = false;
      "full-screen-api.warning.timeout" = 0;
      "full-screen-api.warning.delay" = -1;
    };
  };
}
