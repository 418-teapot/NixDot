{
  config,
  pkgs,
  ...
}: {
  home = {
    username = "wangshuo2";
    homeDirectory = "/home/wangshuo2";
    stateVersion = "26.11";
  };

  programs.git.settings.user = {
    name = "wangshuo2";
    email = "wangshuo2@cambricon.com";
  };

  imports = [
    ./common.nix
    ./packages/agent/opencode-compat.nix
  ];
}
