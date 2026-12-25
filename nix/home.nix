{ pkgs, ... }:

{
  home.username = builtins.getEnv "USER";
  home.homeDirectory = builtins.getEnv "HOME";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    atuin
    bat
    beam.packages.erlang_29.erlang
    beam.packages.erlang_29.rebar3
    blueutil
    delta
    direnv
    exercism
    eza
    fd
    fzf
    gh
    ghq
    git
    git-filter-repo
    gleam
    harper
    herdr
    hunk
    jq
    lua-language-server
    mise
    neovim
    nightlight
    opencode
    pgcli
    postgresql
    pyright
    ripgrep
    rust-analyzer
    tealdeer
    tmux
    tree
    tree-sitter
    typescript-language-server
    usql
    uv
    vivid
    zoxide
    zsh-abbr
  ];

  programs.home-manager.enable = true;
}
