{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.tunet-bash;
in
{
  options.services.tunet-bash = {
    enable = lib.mkEnableOption "Tsinghua University network authentication";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ./package.nix { };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
      description = "The tunet-bash package providing the CLI and systemd units.";
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.externalPath;
      default = null;
      example = "/run/secrets/tunet-bash.env";
      description = ''
        Absolute path to a systemd EnvironmentFile containing TUNET_USERNAME
        and the Base64-encoded TUNET_PASSWORD. The service reads it at run
        time. When unset, it uses the service user's tunet-bash credential file.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    systemd.packages = [ cfg.package ];
    systemd.timers.tunet-bash.wantedBy = [ "timers.target" ];
    systemd.services.tunet-bash = {
      serviceConfig.User = lib.mkDefault "root";
      serviceConfig.EnvironmentFile = lib.mkIf (cfg.environmentFile != null) cfg.environmentFile;
      environment.TUNET_SKIP_CACHED_CREDENTIALS = lib.mkIf (cfg.environmentFile != null) "1";
    };
  };
}
