{
  pkgs,
  neovim-nightly-overlay,
  arto,
  pi,
  user,
  ...
}:
let
  neovim-nightly = neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;
  arto-pkg = arto.packages.${pkgs.stdenv.hostPlatform.system}.default;
  isPersonal = user == "itsuki54";
in
{
  environment.systemPackages =
    (with pkgs; [
      vim
      aqua
      tmux
      nixd
      nixfmt
      btop
      lua5_5
      lima
      postgresql_18
      pgformatter
      qemu
      sheldon
      switchaudio-osx
      bat
      colima
      direnv
      docker-client
      fd
      fzf
      lsd
      sd
      starship
      tree-sitter
      xh
      zoxide
      usage
      mprocs
      ghq
      delta
      stylua
      go-task
      redis
      podman
      just
      macism
      cmake
      wezterm
      trivy
      osv-scanner
      gitleaks
      alacritty
      gitu
      kubectl
      rtk
      ghgrab
      _1password-cli
      emacs
      bws
      ghtkn
      pi.packages.${pkgs.stdenv.hostPlatform.system}.coding-agent
      (google-cloud-sdk.withExtraComponents (
        with google-cloud-sdk.components;
        [
          gke-gcloud-auth-plugin
        ]
      ))
    ])
    ++ [
      neovim-nightly
      arto-pkg
    ]
    ++ (if isPersonal then [ pkgs.ollama ] else [ ]);
}
