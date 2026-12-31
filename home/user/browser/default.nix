{ config, pkgs, ... }:

let
  braveNightly =
    (pkgs.callPackage (import "${pkgs.path}/pkgs/applications/networking/browsers/brave/make-brave.nix"
      {
        pname = "brave-nightly";
        version = "1.104.3";
        archives.x86_64-linux = {
          url = "https://github.com/brave/brave-browser/releases/download/v1.104.3/brave-browser-nightly_1.104.3_amd64.deb";
          hash = "sha256:48feb7c7781af26adcb0500859e22ecea96bed8058c5f64f384a5363a9c028cb";
        };
        optStem = "brave-nightly";
        fileStem = "brave-browser-nightly";
        appIdStem = "com.brave.Browser.nightly";
        darwinStem = "Brave Browser Nightly";
        changelogFile = "CHANGELOG_DESKTOP.md";
        homepage = "https://brave.com/download-nightly/";
        innerBinary = "brave";
      }
    ) { }).overrideAttrs
      (old: {
        # The shared packaging helper assumes the stable channel's launcher.
        installPhase =
          builtins.replaceStrings
            [ "brave-browser-stable" "product_logo_\${icon}.png" ]
            [ "brave-browser-nightly" "product_logo_\${icon}_nightly.png" ]
            old.installPhase;
        meta = old.meta // {
          mainProgram = "brave-nightly";
        };
      });
in
{
  nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    bitwarden-desktop
    braveNightly
  ];

  programs.brave = {
    enable = true;
    package = pkgs.brave.overrideAttrs (_: rec {
      version = "1.101.68";
      src = pkgs.fetchurl {
        url = "https://github.com/brave/brave-browser/releases/download/v${version}/brave-browser_${version}_amd64.deb";
        hash = "sha256:b42cd44a50005c4bae9779ce6376051336722da3de0672fb5260d9c472a0cb25";
      };
    });

    extensions = [
      { id = "dbepggeogbaibhgnhhndojpepiihcmeb"; } # Vimium
    ];
  };

  programs.firefox = {
    enable = true;

    policies.ExtensionSettings = {
      "KeeperFFStoreExtension@KeeperSecurityInc" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/keeper-password-manager/latest.xpi";
      };

      "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/vimium-ff/latest.xpi";
      };
    };
  };
}
