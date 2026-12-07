{
  lib,
  pkgs,
  ...
}: let
  user = "kaktus";
  asUser = ''launchctl asuser "$(id -u -- ${user})" sudo --user=${user} --'';
  # Control Center layout is JSON inside plist data values, written as minified JSON
  ccData = name:
    pkgs.writeText "controlcenter-${name}.json"
    (builtins.toJSON (lib.importJSON ./dotfiles/controlcenter/${name}.json));
  # Wacom and Karabiner-Elements stay installed, but their background services are off
  # (Karabiner 15+ uses the -v3 labels). WireGuard is not opened at login; tunnels still
  # connect from System Settings > VPN.
  userAgents = [
    "com.wacom.DataStoreMgr"
    "Wacom_IOManager"
    "com.wacom.wacomtablet"
    "com.wireguard.macos.login-item-helper"
    "org.pqrs.service.agent.Karabiner-Core-Service-v3"
    "org.pqrs.service.agent.Karabiner-Console-User-Server-v3"
    "org.pqrs.service.agent.Karabiner-MultitouchExtension-v3"
    "org.pqrs.service.agent.Karabiner-Core-Service"
    "org.pqrs.service.agent.Karabiner-Menu"
    "org.pqrs.service.agent.Karabiner-MultitouchExtension"
    "org.pqrs.service.agent.Karabiner-NotificationWindow"
    "org.pqrs.service.agent.karabiner_console_user_server"
    "org.pqrs.service.agent.karabiner_session_monitor"
    "org.pqrs.service.agent.karabiner_grabber"
  ];
  systemDaemons = [
    "com.wacom.UpdateHelper"
    "org.pqrs.service.daemon.Karabiner-Core-Service-v3"
    "org.pqrs.service.daemon.Karabiner-VirtualHIDDevice-Daemon-v3"
    "org.pqrs.service.daemon.Karabiner-Core-Service"
    "org.pqrs.service.daemon.Karabiner-VirtualHIDDevice-Daemon"
    "org.pqrs.service.daemon.karabiner_grabber"
  ];
in {
  nix = {
    settings = {
      experimental-features = ["nix-command" "flakes"];
      extra-platforms = ["x86_64-darwin" "aarch64-darwin"];
    };
    # Sundays 03:00: delete generations older than 14 days
    gc = {
      automatic = true;
      interval = {
        Weekday = 0;
        Hour = 3;
        Minute = 0;
      };
      options = "--delete-older-than 14d";
    };
    optimise.automatic = true;
  };
  nixpkgs.config.allowUnfree = true;

  # Victor Mono for kitty and nvim; qutebrowser uses Inter and Source Serif too
  fonts.packages = with pkgs; [
    nerd-fonts.victor-mono
    inter
    source-serif
    (callPackage ./dotfiles/desktop-fonts.nix {})
  ];

  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false; # home-manager runs compinit; twice doubled startup time
  };

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true; # Touch ID inside tmux too
  };

  networking = {
    computerName = "Berke \"KAKTUS\" DİNÇ";
    localHostName = "Berke-KAKTUS-DINC-3";
    applicationFirewall = {
      enable = true;
      blockAllIncoming = false;
      allowSigned = true;
      allowSignedApp = true;
      enableStealthMode = false;
    };
  };

  system = {
    primaryUser = user;
    stateVersion = 5; # don't change

    defaults = {
      dock = {
        orientation = "bottom";
        autohide = true;
        autohide-delay = 0.16;
        autohide-time-modifier = 0.1;
        mru-spaces = false;
        tilesize = 50;
        largesize = 70;
        magnification = true;
        mouse-over-hilite-stack = true;
        mineffect = "genie";
        showhidden = true;
        scroll-to-open = true;
        minimize-to-application = true;
        show-recents = false;
        showAppExposeGestureEnabled = true;
        showMissionControlGestureEnabled = true;
        expose-group-apps = false; # Mission Control: don't group windows by app
        # hot corners
        wvous-bl-corner = 11; # Launchpad
        wvous-br-corner = 14; # Quick Note
        wvous-tl-corner = 4; # Desktop
        wvous-tr-corner = 12; # Notification Center
        persistent-apps = [
          "/System/Applications/Apps.app"
          "/Applications/Safari.app"
          "${pkgs.kitty}/Applications/kitty.app"
          "/System/Applications/System Settings.app"
          "/System/Applications/iPhone Mirroring.app"
        ];
        persistent-others = [];
      };

      NSGlobalDomain = {
        KeyRepeat = 2;
        InitialKeyRepeat = 15;
        AppleKeyboardUIMode = 0;
        AppleShowScrollBars = "Automatic";
        NSAutomaticCapitalizationEnabled = true;
        NSAutomaticPeriodSubstitutionEnabled = true;
        _HIHideMenuBar = false;
        NSWindowShouldDragOnGesture = true;
        AppleInterfaceStyleSwitchesAutomatically = true; # auto dark/light
        AppleMeasurementUnits = "Centimeters";
        AppleMetricUnits = 1;
        AppleTemperatureUnit = "Celsius";
        "com.apple.trackpad.scaling" = 1.5; # tracking speed
        "com.apple.trackpad.forceClick" = true;
        "com.apple.swipescrolldirection" = true;
        "com.apple.sound.beep.volume" = 0.6074452;
        "com.apple.springing.enabled" = true;
        "com.apple.springing.delay" = 0.49960827827453613;
        AppleEnableMouseSwipeNavigateWithScrolls = true;
        AppleScrollerPagingBehavior = false;
        AppleReduceDesktopTinting = false;
      };
      ".GlobalPreferences" = {
        "com.apple.mouse.scaling" = 1.5;
        "com.apple.sound.beep.sound" = "/System/Library/Sounds/Tink.aiff";
      };
      # no .DS_Store on network and USB drives
      desktopservices = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };
      hitoolbox.AppleFnUsageType = "Change Input Source"; # globe key
      menuExtraClock = {
        ShowDate = 2;
        Show24Hour = false;
        ShowAMPM = false;
        FlashDateSeparators = false;
        IsAnalog = true;
        ShowDayOfWeek = false;
        ShowSeconds = false;
      };
      loginwindow.GuestEnabled = false;
      finder = {
        AppleShowAllExtensions = true;
        AppleShowAllFiles = true;
        FXDefaultSearchScope = "SCcf"; # search the current folder
        FXPreferredViewStyle = "icnv";
        NewWindowTarget = "Recents";
        ShowExternalHardDrivesOnDesktop = true;
        ShowHardDrivesOnDesktop = false;
        ShowRemovableMediaOnDesktop = true;
        ShowPathbar = true;
        ShowStatusBar = false;
        FXRemoveOldTrashItems = true; # empty trash after 30 days
      };
      controlcenter = {
        BatteryShowPercentage = true;
        Sound = false; # no sound icon in the menu bar
      };
      ActivityMonitor = {
        IconType = 0;
        OpenMainWindow = true;
        ShowCategory = 100;
      };
      spaces.spans-displays = false;
      WindowManager = {
        GloballyEnabled = true; # Stage Manager
        StageManagerHideWidgets = false;
        EnableTiledWindowMargins = true;
        AppWindowGroupingBehavior = true; # show all windows of an app at once
        AutoHide = false;
        HideDesktop = false;
        StandardHideWidgets = false;
      };
      trackpad = {
        Dragging = true;
        Clicking = true;
        DragLock = false;
        ActuateDetents = true;
        ForceSuppressed = false;
        TrackpadRightClick = true;
        TrackpadCornerSecondaryClick = 0;
        TrackpadFourFingerHorizSwipeGesture = 2;
        TrackpadFourFingerVertSwipeGesture = 2;
        TrackpadFourFingerPinchGesture = 2;
        TrackpadMomentumScroll = true;
        TrackpadPinch = true;
        TrackpadRotate = true;
        TrackpadTwoFingerDoubleTapGesture = true;
        TrackpadTwoFingerFromRightEdgeSwipeGesture = 3;
        # three finger drag; three finger swipes and taps are off
        TrackpadThreeFingerDrag = true;
        TrackpadThreeFingerHorizSwipeGesture = 0;
        TrackpadThreeFingerVertSwipeGesture = 0;
        TrackpadThreeFingerTapGesture = 0;
        # light click
        FirstClickThreshold = 0;
        SecondClickThreshold = 0;
      };

      # settings without a nix-darwin option
      CustomUserPreferences = {
        NSGlobalDomain = {
          AppleActionOnDoubleClick = "Maximize"; # double click on a title bar
          "com.apple.scrollwheel.scaling" = 0.3125;
          "com.apple.trackpad.scrolling" = 0.3125;
          # orange accent and highlight, liquid glass tint
          AppleAccentColor = 1;
          AppleHighlightColor = "1.000000 0.874510 0.701961 Orange";
          NSGlassTintAmount = 0.4119107;
          # language and region
          AppleLanguages = ["en-TR" "tr-TR"];
          AppleLocale = "en_TR";
          AppleFirstWeekday.gregorian = 2; # Monday
        };
        # keyboard: Turkish Q only
        "com.apple.HIToolbox" = let
          turkishQ = {
            InputSourceKind = "Keyboard Layout";
            "KeyboardLayout ID" = -35;
            "KeyboardLayout Name" = "Turkish-QWERTY";
          };
          inputMethod = id: {
            InputSourceKind = "Non Keyboard Input Method";
            "Bundle ID" = id;
          };
        in {
          AppleEnabledInputSources = [
            (inputMethod "com.apple.CharacterPaletteIM")
            (inputMethod "com.apple.PressAndHold")
            turkishQ
            (inputMethod "com.apple.inputmethod.ironwood")
          ];
          AppleSelectedInputSources = [
            (inputMethod "com.apple.PressAndHold")
            turkishQ
          ];
        };
        # input source menu hidden
        "com.apple.TextInputMenu".visible = false;
        "com.apple.TextInputMenuAgent"."NSStatusItem VisibleCC Item-0" = false;
        # menu bar items and their order (distance from the right edge)
        "com.apple.controlcenter" = {
          RemoteLiveActivitiesEnabled = true;
          "NSStatusItem Visible BentoBox" = true;
          "NSStatusItem Visible Shortcuts" = true;
          "NSStatusItem Visible KeyboardBrightness" = false;
          "NSStatusItem VisibleCC Battery" = true;
          "NSStatusItem VisibleCC BentoBox-0" = true;
          "NSStatusItem VisibleCC Clock" = true;
          "NSStatusItem VisibleCC WiFi" = true;
          "NSStatusItem Preferred Position BentoBox" = 74.0;
          "NSStatusItem Preferred Position WiFi" = 108.0;
          "NSStatusItem Preferred Position BentoBox-0" = 124.0;
          "NSStatusItem Preferred Position Battery" = 146.0;
          "NSStatusItem Preferred Position KeyboardBrightness" = 430.0;
          "NSStatusItem Preferred Position Shortcuts" = 455.0;
        };
        # Control Center modules: 2 = shown in the menu bar, 8/24 = hidden
        "~${user}/Library/Preferences/ByHost/com.apple.controlcenter" = {
          AccessibilityShortcuts = 4;
          AirDrop = 8;
          Battery = 6;
          BatteryShowEnergyMode = 1;
          Bluetooth = 8;
          FocusModes = 8;
          Hearing = 1;
          KeyboardBrightness = 9;
          MusicRecognition = 1;
          NowPlaying = 0;
          ScreenMirroring = 24;
          ShowSuggestions = true;
          Siri = 8;
          Spotlight = 8;
          StageManager = 24;
          UserSwitcher = 8;
          VPN = 8;
          VoiceControl = 8;
          Weather = 8;
          WiFi = 2;
        };
        # screen saver after 5 minutes
        "~${user}/Library/Preferences/ByHost/com.apple.screensaver" = {
          idleTime = 300;
          showClock = true;
        };
        "com.apple.loginwindow".TALLogoutSavesState = false; # don't reopen windows at login
        "com.apple.screencapture" = {
          showsClicks = true;
          style = "selection";
          target-screenshot = "file";
          target-screenrecording = "file";
        };
        "com.apple.AdLib".allowApplePersonalizedAdvertising = false;
        "com.apple.dock" = {
          springboard-rows = 5;
          wvous-bl-modifier = 0;
          wvous-br-modifier = 0;
          wvous-tl-modifier = 0;
          wvous-tr-modifier = 0;
        };
        "com.apple.finder" = import ./dotfiles/finder-views.nix;
        "com.apple.symbolichotkeys".AppleSymbolicHotKeys = import ./dotfiles/symbolichotkeys.nix;
        # Siri and Apple Intelligence off, dictation on
        "com.apple.assistant.support" = {
          "Assistant Enabled" = false;
          "Dictation Enabled" = true;
        };
        "com.apple.Siri" = {
          StatusMenuVisible = false;
          TypeToSiriEnabled = false;
          VoiceTriggerUserEnabled = false;
          UserHasDeclinedEnable = true;
          ContinuousSpellCheckingEnabled = false;
          GrammarCheckingEnabled = true;
        };
        "com.apple.CloudSubscriptionFeatures.optIn" = {
          "956611024" = false;
          auto_opt_in = false;
        };
        # apps
        "com.MrKai77.Loop" = import ./dotfiles/loop.nix;
        "com.vorssaint.utils" = import ./dotfiles/vorssaint.nix;
        "com.kairos.duetMac" = import ./dotfiles/duet.nix;
        "org.hammerspoon.Hammerspoon" = {
          MJShowMenuIconKey = true;
          SUAutomaticallyUpdate = false;
          SUEnableAutomaticChecks = false;
          SUSendProfileInfo = false;
        };
      };
    };

    activationScripts = {
      # pmset, because nix-darwin's power options can't tell battery from charger
      power.text = ''
        /usr/bin/pmset -b displaysleep 2 lessbright 1 womp 0
        /usr/bin/pmset -c displaysleep 10 womp 1
        /usr/bin/pmset -a sleep 1 disksleep 10 lowpowermode 0 powernap 1 ttyskeepawake 1 tcpkeepalive 1
      '';
      postActivation.text = ''
        echo >&2 "control center layout..."
        ${asUser} defaults write com.apple.controlcenter ControlCenterDisplayableChronoControlsProviderConfiguration -data "$(/usr/bin/xxd -p ${ccData "controls"} | tr -d '\n')"
        ${asUser} defaults -currentHost write com.apple.controlcenter.bentoboxes boxes -data "$(/usr/bin/xxd -p ${ccData "layout"} | tr -d '\n')"
        killall -qu ${user} ControlCenter || true

        echo >&2 "disabling Wacom, Karabiner-Elements and WireGuard login services..."
        uid="$(id -u -- ${user})"
        for agent in ${toString userAgents}; do
          launchctl disable "gui/$uid/$agent" 2>/dev/null || true
          launchctl bootout "gui/$uid/$agent" 2>/dev/null || true
        done
        for daemon in ${toString systemDaemons}; do
          launchctl disable "system/$daemon" 2>/dev/null || true
          launchctl bootout "system/$daemon" 2>/dev/null || true
        done
        killall -qu ${user} TabletDriver WacomTabletDriver WacomTouchDriver UpgradeHelper || true

        # apply keyboard shortcuts without logging out
        ${asUser} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u || true
      '';
    };
  };
}
