# Claude Code configuration, shared across every machine via common.nix.
# Manages individual files under ~/.claude/ (settings, global memory, and
# room for agents/commands/skills) while leaving runtime state untouched.
{ pkgs-unstable, ... }:
{
  programs.claude-code = {
    enable = true;
    package = pkgs-unstable.claude-code;

    # ~/.claude/settings.json — managed declaratively, so it is identical on
    # every machine. Note: Claude can no longer self-edit this (e.g. changing
    # the model via /config won't persist across a rebuild).
    settings = {
      model = "opus[1m]";

      # Keep credentials out of Claude's context. Deny beats allow at every
      # scope, so projects can't re-allow these. A Read rule also blocks
      # Edit/Write and recognised shell readers (cat, head, ...), but not a
      # script that opens the file itself: this is a guardrail, not a sandbox.
      # `//` anchors at the filesystem root, `~/` at home.
      permissions.deny = [
        # Credential stores
        "Read(~/.ssh/**)"
        "Read(~/.gnupg/**)"
        "Read(~/.aws/**)"
        "Read(~/.azure/**)"
        "Read(~/.config/gcloud/**)"
        "Read(~/.config/gh/**)"
        "Read(~/.kube/**)"
        "Read(~/.docker/config.json)"
        "Read(~/.claude/.credentials.json)"
        "Read(~/.git-credentials)"
        "Read(~/.netrc)"
        "Read(~/.npmrc)"
        "Read(~/.pypirc)"
        "Read(~/.secrets)"

        # Project secrets, in any directory. Variants are listed one by one
        # because `.env.*` would also block `.env.example`.
        "Read(//**/.env)"
        "Read(//**/.env.local)"
        "Read(//**/.env.*.local)"
        "Read(//**/.env.development)"
        "Read(//**/.env.staging)"
        "Read(//**/.env.production)"
        "Read(//**/*.pem)"

        # Commands that print stored credentials
        "Bash(gh auth token *)"
        "Bash(security find-generic-password *)"
        "Bash(security find-internet-password *)"
        "Bash(security dump-keychain *)"
      ];
    };

    # ~/.claude/CLAUDE.md — global instructions applied everywhere.
    # memory = ''
    #   # Global guidance
    # '';

    # ~/.claude/skills/commit/ — concise Conventional-Commits author.
    skills.commit = ./claude/skills/commit;

    # ~/.claude/skills/draft-prompt/ — spar + investigate, then draft a prompt.
    skills.draft-prompt = ./claude/skills/draft-prompt;

    # Drop more files in ./claude/ as these grow:
    # agents.my-agent = ./claude/agents/my-agent.md;
    # commands.deploy = ./claude/commands/deploy.md;
  };
}
