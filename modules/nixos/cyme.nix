# ADAPTED: pasted block used `my.xdg.desktopTuiEntries` (an option from the other
# config; it does not exist here). Same script, installed with a normal desktop entry.
{ pkgs, lib, ... }:
let
  cymeScript = pkgs.writeShellScriptBin "cyme-script" "${lib.getExe pkgs.cyme} --headings --tree --hide-buses; read -p 'Press ENTER to exit. '";
in
{
  environment.systemPackages = [
    pkgs.cyme
    cymeScript
    (pkgs.makeDesktopItem {
      name = "cyme";
      desktopName = "Cyme";
      exec = "cyme-script";
      terminal = true;
      categories = [ "System" ];
    })
  ];
}
