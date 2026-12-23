{
  # Shared desktop preferences for Darwin workstations.
  system.defaults.dock = {
    autohide = true;
    show-recents = false;
    mru-spaces = false;
    tilesize = 48;
    magnification = false;
    showhidden = true;
    mouse-over-hilite-stack = true;

    # zero out animations
    autohide-delay = 0.0;
    autohide-time-modifier = 0.0;
    expose-animation-duration = 0.0;
    launchanim = false;

    # disable hot corners (1 = "no action")
    wvous-tl-corner = 1;
    wvous-tr-corner = 1;
    wvous-bl-corner = 1;
    wvous-br-corner = 1;
  };
  # KEYBOARD / GLOBAL
  system.defaults.NSGlobalDomain = {
    InitialKeyRepeat = 15; # lower = shorter delay before repeat
    KeyRepeat = 2; # lower = faster repeat
    ApplePressAndHoldEnabled = false; # repeat key instead of accent popup
    AppleShowAllExtensions = true;
    NSAutomaticCapitalizationEnabled = false;
    NSAutomaticSpellingCorrectionEnabled = false;
    NSDocumentSaveNewDocumentsToCloud = false;
    AppleShowScrollBars = "WhenScrolling";
    NSAutomaticWindowAnimationsEnabled = false; # windows appear without the zoom-in
    AppleSpacesSwitchOnActivate = false; # don't switch Spaces implicitly when activating an app
    NSWindowShouldDragOnGesture = true; # Cmd+Ctrl drag anywhere on a window (PaperWM intercepts for tiled)
    AppleKeyboardUIMode = 3; # tab through all dialog controls
    NSNavPanelExpandedStateForSaveMode = true;
  };
  system.defaults.finder = {
    AppleShowAllExtensions = true;
    ShowPathbar = true;
    FXPreferredViewStyle = "Nlsv"; # list view
    _FXShowPosixPathInTitle = true;
    _FXSortFoldersFirst = true;
    FXEnableExtensionChangeWarning = false;
    FXDefaultSearchScope = "SCcf"; # current folder instead of whole Mac
  };

  system.defaults.universalaccess.reduceMotion = true;

  system.defaults.CustomUserPreferences."com.apple.dock".workspaces-auto-swoosh = false;
  system.defaults.CustomUserPreferences."com.apple.finder".DisableAllAnimations = true;
  system.defaults.CustomUserPreferences."com.apple.desktopservices" = {
    DSDontWriteNetworkStores = true;
    DSDontWriteUSBStores = true;
  };

  system.defaults.menuExtraClock.Show24Hour = true;
  system.defaults.screencapture.location = "~/Downloads";
  #system.defaults.trackpad.Clicking = true;
  #system.defaults.trackpad.TrackpadThreeFingerDrag = true;

  # hammerspoon reads ~/.hammerspoon unless told otherwise; point it at
  # ~/.config/hammerspoon so its config is linked like the rest of dots/
  system.defaults.CustomUserPreferences."org.hammerspoon.Hammerspoon" = {
    MJConfigFile = "~/.config/hammerspoon/init.lua";
  };

  # ================== UNSHITTIFY (from ncc's darwin-unshittify) ==================
  system.defaults.loginwindow.GuestEnabled = false;

  # require password immediately after sleep / screensaver
  system.defaults.screensaver.askForPassword = true;
  system.defaults.screensaver.askForPasswordDelay = 0;

  system.defaults.LaunchServices.LSQuarantine = false; # no "are you sure you want to open" nag

  # personalized ads off (no native option → raw preferences-domain write)
  system.defaults.CustomUserPreferences."com.apple.AdLib" = {
    allowApplePersonalizedAdvertising = false;
  };
}
