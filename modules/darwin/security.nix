{
  security.pam.services.sudo_local = {
    enable = true;
    touchIdAuth = true;
    # keep Touch ID working inside tmux
    reattach = true;
  };
}
