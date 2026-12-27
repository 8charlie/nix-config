{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    (neovim.override {viAlias = true;})

    basedpyright
    ruff

    nil
    alejandra

    cargo
    rust-analyzer
    rustfmt

    clang-tools

    lua-language-server

    harper

    nodejs
    luarocks
    tree-sitter
    ripgrep
    fd
    fzf
  ];

  # nix-darwin has no programs.neovim, so defaultEditor isn't available there
  environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };
}
