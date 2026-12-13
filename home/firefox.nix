{
  pkgs,
  lib,
  ...
}: let
  sharedBrowser = {
    enable = true;

    # on darwin the apps come from homebrew casks (signed, self-updating);
    # home-manager only writes their config
    package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;

    # home-manager takes a flat list here, not `nativeMessagingHosts.packages`
    nativeMessagingHosts = [pkgs.tridactyl-native];

    policies = {
      # bitwarden replaces the built-in password manager
      PasswordManagerEnabled = false;
      OfferToSaveLogins = false;
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;
      # features arkenfox can only default off
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DisableFirefoxAccounts = true;
      DontCheckDefaultBrowser = true;
      # use the xdg portal's file dialog (KDE's, see
      # modules/nixos/desktop/filechooser.nix) rather than GTK's own; outside
      # flatpak/snap firefox otherwise only does so with GTK_USE_PORTAL=1.
      # Ignored on macOS.
      Preferences."widget.use-xdg-desktop-portal.file-picker" = {
        Value = 1;
        Status = "default";
      };
      # extensions keyed by GUID; installed from AMO and auto-updated
      # by firefox itself
      ExtensionSettings =
        lib.mapAttrs' (slug: guid: {
          name = guid;
          value = {
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
            installation_mode = "force_installed";
          };
        }) {
          ublock-origin = "uBlock0@raymondhill.net";
          bitwarden-password-manager = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
          tridactyl-vim = "tridactyl.vim@cmcaine.co.uk";
          darkreader = "addon@darkreader.org";
          violentmonkey = "{aecec67f-0d10-4fa7-b7c7-609a2db280cf}";
          raindropio = "jid0-adyhmvsP91nUO8pRv0Mn2VKeB84@jetpack";
        };
    };
  };
in {
  programs.firefox = sharedBrowser;

  programs.librewolf =
    sharedBrowser
    // {
      # without a package, darwin policies go to the app's defaults domain;
      # home-manager has no default for librewolf, so name the cask's bundle id
      darwinDefaultsId = "net.librewolf.librewolf";
      settings = {
        "privacy.resistFingerprinting" = true;
        "privacy.resistFingerprinting.exemptedDomains" = "claude.ai";
      };
    };
}
