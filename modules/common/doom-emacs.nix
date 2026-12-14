{
  lib,
  pkgs,
  ...
}: let
  # pgtk is the native Wayland build (niri/hyprland); it has no macOS backend,
  # so darwin takes the default build, which is the Cocoa one there
  baseEmacs =
    if pkgs.stdenv.hostPlatform.isDarwin
    then pkgs.emacs
    else pkgs.emacs-pgtk;

  # The module must match the Elisp Doom installs, so its rev is read from the
  # :pin in dots/doom/packages.el.
  packagesEl = builtins.readFile ../../dots/doom/packages.el;
  pinOf = pkg: let
    m = builtins.match ''.*\(package! ${pkg} :pin "([0-9a-f]{40})"\).*'' packagesEl;
  in
    if m == null
    then throw "dots/doom/packages.el has no :pin for ${pkg}"
    else builtins.head m;
  ghostelRev =
    lib.throwIfNot (pinOf "evil-ghostel" == pinOf "ghostel")
    "dots/doom/packages.el pins ghostel and evil-ghostel to different revs"
    (pinOf "ghostel");

  # Build ghostel's native libghostty module from source rather than letting
  # `M-x ghostel-download-module' fetch an unverified binary from GitHub
  # Releases. The rev is in both fetchers' names (src's, and zigDeps' through
  # `version'), so a new pin fails on their hashes instead of silently reusing
  # the old fetch.
  ghostelModule = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "ghostel-module";
    version = builtins.substring 0 7 ghostelRev;
    src = pkgs.fetchFromGitHub {
      name = "ghostel-${ghostelRev}-source";
      owner = "dakra";
      repo = "ghostel";
      rev = ghostelRev;
      hash = "sha256-HkvBuLGQIayE97UHECIAlcyXiCeR46DegN45wsnWieo=";
    };

    zigDeps = pkgs.zig_0_17.fetchDeps {
      inherit (finalAttrs) src pname version;
      fetchAll = true;
      hash = "sha256-3pDE8/KCzHR08VqAHJR6rdMOGARCyH0tc5UTOeCvs14=";
    };

    nativeBuildInputs =
      [pkgs.zig_0_17]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [pkgs.xcbuild];

    # No EMACS_INCLUDE_DIR: build.zig then uses ghostel's vendored
    # emacs-module.h, which keeps this derivation independent of the Emacs
    # build, so an Emacs update doesn't force a local Zig rebuild.

    dontSetZigDefaultFlags = true;
    doCheck = true;
    zigCheckFlags = [
      "-Dcpu=baseline"
      "-Doptimize=ReleaseFast"
    ];
    zigBuildFlags = finalAttrs.zigCheckFlags;

    postConfigure = ''
      cp -rLT ${finalAttrs.zigDeps} "$ZIG_GLOBAL_CACHE_DIR/p"
      chmod -R u+w "$ZIG_GLOBAL_CACHE_DIR/p"
    '';

    strictDeps = true;
    __structuredAttrs = true;
  });

  libExt = pkgs.stdenv.hostPlatform.extensions.sharedLibrary;

  # Doom installs its own packages with straight.el, but the tree-sitter
  # grammars for the +tree-sitter languages in dots/doom/init.el come prebuilt
  # from nixpkgs, built against Emacs's own tree-sitter. The wrapper puts them
  # on `treesit-extra-load-path', so Doom never offers to compile its own.
  emacs = (pkgs.emacsPackagesFor baseEmacs).emacsWithPackages (epkgs: [
    (epkgs.treesit-grammars.with-grammars (g: [
      g.tree-sitter-c
      g.tree-sitter-cpp
      g.tree-sitter-python
      g.tree-sitter-rust
    ]))
  ]);

  # pdf-tools (:tools pdf) needs the native epdfinfo server; Doom's
  # `pdf-tools-install' can't compile it on NixOS. Extract just the prebuilt
  # binary onto PATH so pdf-info finds it via `executable-find' without putting
  # nixpkgs's pdf-tools Elisp on load-path alongside straight's copy.
  # The patch adds :render/palette, which maps colored ink to the theme's
  # accents in midnight mode (dots/doom/config.el); drop it if pdf-tools
  # gains a palette mode upstream.
  pdfTools = pkgs.emacsPackages.pdf-tools.overrideAttrs (old: {
    patches = old.patches or [] ++ [./epdfinfo-palette.patch];
  });
  epdfinfo = pkgs.runCommand "epdfinfo" {} ''
    mkdir -p $out/bin
    ln -s ${pdfTools}/share/emacs/site-lisp/elpa/pdf-tools-*/epdfinfo $out/bin/epdfinfo
  '';

  # Doom itself lives outside the store in ~/.config/emacs, where it keeps its
  # packages and caches. This puts `doom` on PATH for every shell and clones
  # Doom on first use, the same way dots/nvim/init.lua bootstraps lazy.nvim.
  doom = pkgs.writeShellScriptBin "doom" ''
    emacsdir="''${EMACSDIR:-''${XDG_CONFIG_HOME:-$HOME/.config}/emacs}"
    if [ ! -x "$emacsdir/bin/doom" ]; then
      echo "doom: cloning Doom Emacs into $emacsdir" >&2
      ${pkgs.git}/bin/git clone --depth 1 https://github.com/doomemacs/core "$emacsdir" || exit 1
    fi
    exec "$emacsdir/bin/doom" "$@"
  '';
in {
  environment.systemPackages = with pkgs;
    [
      emacs
      doom

      git
      ripgrep
      fd

      epdfinfo

      pandoc

      (aspellWithDicts (dicts: [dicts.en]))

      languagetool

      direnv

      # agent-shell's Claude adapter (dots/doom/config.el)
      claude-agent-acp
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [coreutils-prefixed];

  fonts.packages = with pkgs.nerd-fonts; [
    blex-mono
    pkgs.ibm-plex
    symbols-only
  ];

  home-manager.users.charlie.xdg.dataFile = {
    "ghostel/ghostel-module${libExt}".source = "${ghostelModule}/ghostel-module${libExt}";
    "ghostel/ghostel-module.version".source = "${ghostelModule}/ghostel-module.version";
  };
}
