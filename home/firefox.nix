{
  pkgs,
  lib,
  ...
}: let
  sharedBrowser = {
    enable = true;

    # On darwin the apps come from Homebrew casks, which are signed and update
    # themselves. Home-manager only writes their config.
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
      # Use the XDG portal's file dialog instead of GTK's own. The portal's is
      # KDE's, set in modules/nixos/desktop/filechooser.nix. Outside Flatpak and
      # Snap, Firefox otherwise only uses it with GTK_USE_PORTAL=1. macOS
      # ignores this.
      Preferences."widget.use-xdg-desktop-portal.file-picker" = {
        Value = 1;
        Status = "default";
      };
      # AMO slug = extension GUID. Firefox installs these from AMO and updates
      # them itself.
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
      # Without a package, darwin policies go to the app's defaults domain.
      # Home-manager doesn't know LibreWolf's, so give the cask's bundle ID.
      darwinDefaultsId = "net.librewolf.librewolf";
      settings = {
        "privacy.resistFingerprinting" = true;
        "privacy.resistFingerprinting.exemptedDomains" = "claude.ai";
      };
    };
}
