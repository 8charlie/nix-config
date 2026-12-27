{
  config,
  pkgs,
  ...
}: {
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    icu
    libGL
    libxkbcommon
    libX11
    libXcursor
    libXrandr
    libXi
    qt6.qtbase
  ];

  # Prebuilt binaries with their own OpenSSL (uv's Pythons, among others)
  # look for CA certificates at /etc/ssl/cert.pem, which NixOS doesn't create.
  # Without it, every HTTPS request they make fails verification.
  environment.etc."ssl/cert.pem".source = config.environment.etc."ssl/certs/ca-certificates.crt".source;
}
