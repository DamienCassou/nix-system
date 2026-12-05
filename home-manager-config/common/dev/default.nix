{
  config,
  pkgs,
  pkgs-unstable,
  ...
}:

{
  imports = [
    ./docker.nix
  ];

  programs = {
    bun.enable = true;
    devenv = {
      enable = true;
      package = pkgs-unstable.devenv; # workaround for https://github.com/cachix/devenv/issues/2842
    };
  };

  home.packages =
    with pkgs;
    [
      azure-cli
      bash-language-server
      eslint_d
      inetutils
      jwt-cli
      keep-sorted
      lint-staged
      nodejs_24
      omnisharp-roslyn # for C# development in Monitor
      otel-desktop-viewer
      patch
      patchutils
      prettier
      shellcheck
      terraform
      terraform-ls # LSP for terraform
      treefmt
      typescript # for eglot to work in JS project
      typescript-language-server
      vscode-js-debug
      xz
      yarn
      yq-go
    ]
    ++ (with pkgs-unstable; [
      actionlint # to validate github workflow files
      apm-cli
      dapr-cli
      jfrog-cli
      openspec
      spec-kit
      xc
    ]);

  home = {
    extraOutputsToInstall = [ "devdoc" ];

    file =
      let
        nugetFileContent = ''
          <?xml version="1.0" encoding="utf-8"?>
          <configuration>
            <packageSources>
              <add key="nuget.org" value="https://api.nuget.org/v3/index.json" protocolVersion="3" />
              <add key="local-macbook" value="file://${config.home.homeDirectory}/.nuget/own-packages/" allowInsecureConnections="True" disableTLSCertificateValidation="True" />
              <add key="wktaa" value="https://nuget.pkg.github.com/wk-taa/index.json" />
            </packageSources>
            <packageSourceCredentials>
             <wktaa>
               <add key="Username" value="%WKLUSERNAME%" />
               <add key="ClearTextPassword" value="%WK_GITHUB%" />
             </wktaa>
           </packageSourceCredentials>
          </configuration>
        '';
      in
      {
        ".nuget/NuGet/NuGet.Config".text = nugetFileContent;
        ".config/NuGet/NuGet.Config".text = nugetFileContent;
      };

    sessionPath = [
      config.home.sessionVariables.DOTNET_ROOT
      "${config.home.sessionVariables.DOTNET_ROOT}/tools"
    ];

    sessionVariables = {
      CLEAR_CONSOLE = "false";

      # Prevent .NET Core from sending usage statistics:
      DOTNET_CLI_TELEMETRY_OPTOUT = "true";

      # Tell dotnet where to find the installations
      DOTNET_ROOT = "${config.home.homeDirectory}/.dotnet";

      # I need this variable to be accessible from desktop
      # applications, not only from shell sessions. Using
      # pass-show-password doesn't seem to work for desktop
      # applications, maybe because gpg isn't ready when the session
      # variables are initially set.
      # The error message I get is:
      # > Value: gpg: public key decryption failed: No such file or directory
      # > gpg: decryption failed: No such file or directory
      MY_GITHUB = builtins.readFile ../../../secrets/MY_GITHUB;
      WK_GITHUB = builtins.readFile ../../../secrets/WK_GITHUB;
      ARTIFACTORY_USERNAME = "damien.cassou";
      ARTIFACTORY_USER = "damien.cassou";
      ARTIFACTORY_TOKEN = builtins.readFile ../../../secrets/ARTIFACTORY_TOKEN;
      WK_GROUP_NPM_TOKEN = builtins.readFile ../../../secrets/ARTIFACTORY_TOKEN;
    };
  };
}
