# SSH client configuration, shared across every machine via common.nix.
#
# We rely on the OS/session ssh-agent rather than spawning one from the shell
# rc files. macOS provides one via launchd; on Linux we run one ourselves via
# services.ssh-agent below. `AddKeysToAgent 30m` loads a key into that agent on
# first use with a 30-minute lifetime, so no manual `ssh-agent` is needed and
# keys don't live in the agent indefinitely.
{ pkgs, lib, ... }:
{
  programs.ssh = {
    enable = true;

    # `enableDefaultConfig` defaults to true but is being deprecated and emits
    # a build warning. Opt out; ssh's own built-in defaults cover the rest.
    enableDefaultConfig = false;

    settings."*" = {
      # Add keys to the agent on first use, expiring them after 30 minutes
      # (mirrors the old `ssh-agent -t 1800`).
      AddKeysToAgent = "30m";
    }
    // lib.optionalAttrs pkgs.stdenv.isDarwin {
      # macOS only: read key passphrases from the login keychain. `IgnoreUnknown`
      # keeps this harmless on any ssh build that doesn't recognise the option.
      IgnoreUnknown = "UseKeychain";
      UseKeychain = "yes";
    };
  };

  # Linux machines have no ssh-agent by default, so run one as a systemd user
  # service. macOS already provides an agent (via launchd) wired to the login
  # keychain, so enabling this there would spawn a second agent and hijack
  # SSH_AUTH_SOCK — leave it off on Darwin.
  services.ssh-agent = {
    enable = pkgs.stdenv.isLinux;
    # Agent-side backstop so keys expire even if added outside ssh (e.g. a bare
    # `ssh-add`). 1800s = 30m, matching AddKeysToAgent above.
    defaultMaximumIdentityLifetime = 1800;
  };
}
