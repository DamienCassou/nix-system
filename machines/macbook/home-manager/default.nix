{ config, pkgs, ... }:

let
  home = config.home.homeDirectory;
in
{
  imports = [
    ../../../home-manager-config/common
    ../../../home-manager-config/darwin
    ./unison.nix
    ./jira-and-pr-syncer.nix
  ];

  programs.emacs.extraPackages = epkgs: [
    pkgs.notmuch.emacs
  ];

  programs.firefox.profiles.home-manager.bookmarks.settings = [
    {
      name = "Bookmarks Toolbar";
      toolbar = true;
      inherit ((pkgs.callPackage ./firefox-toolbar.nix { })) bookmarks;
    }
  ];

  programs.git.maintenance.repositories = [
    "${home}/work/setup/monitor"
  ];
}
