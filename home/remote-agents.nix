{
  config,
  lib,
  ...
}: {
  home = {
    shellAliases = {
      claude-vps = "ssh -t vps 'sudo docker exec -it claude-box bash'";
      codex-vps = "ssh -t vps 'sudo docker exec -it claude-box codex'";
    };

    activation.ensureWorkspaceDir = lib.hm.dag.entryAfter ["writeBoundary"] ''
      run mkdir -p "${config.home.homeDirectory}/Documents/Workspace"
    '';
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = ["${config.home.homeDirectory}/.config/colima/ssh_config"];
    settings = {
      vps = {
        HostName = "213.202.208.121";
        User = "dalli-kaktus";
        IdentityFile = "~/.ssh/server";
        IdentitiesOnly = true;
        ServerAliveInterval = 30;
        ServerAliveCountMax = 3;
      };
      vps-git = {
        HostName = "213.202.208.121";
        User = "git";
        IdentityFile = "~/.ssh/server";
        IdentitiesOnly = true;
      };
    };
  };

  services.syncthing = {
    enable = true;
    overrideDevices = false;
    overrideFolders = false;
    settings = {
      devices.vps = {
        id = "YMGXOYK-2BIE3RA-T272YWK-XXANHDR-HCFEUKR-WN4N5DR-RLSX4YJ-2D37PQG";
        addresses = [
          "tcp://213.202.208.121:22000"
          "quic://213.202.208.121:22000"
          "dynamic"
        ];
      };
      folders.workspace = {
        id = "workspace";
        label = "Workspace";
        path = "${config.home.homeDirectory}/Documents/Workspace";
        devices = ["vps"];
        ignorePerms = true;
      };
    };
  };
}
