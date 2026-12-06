# Quiet boot with a splash screen (your boot.nix already sets quiet and loglevel=3).
{ ... }:
{
  boot = {
    plymouth.enable = true;
    consoleLogLevel = 3;
    kernelParams = [ "splash" ];
  };
}
