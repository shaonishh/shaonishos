{ pkgs, lib, ... }:
let
  voiceName = "en_US-amy-medium";
  voiceBase = "https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/amy/medium";

  voice = pkgs.linkFarm "piper-voice-${voiceName}" [
    {
      name = "${voiceName}.onnx";
      path = pkgs.fetchurl {
        url = "${voiceBase}/${voiceName}.onnx";
        hash = "sha256-z5zN7FnwWt7kcXP2+02J6LDF8wwXh0jSVy/k79HSckw=";
      };
    }
    {
      name = "${voiceName}.onnx.json";
      path = pkgs.fetchurl {
        url = "${voiceBase}/${voiceName}.onnx.json";
        hash = "sha256-J0kMIZfj57VmsFH8Cx2uISAOcrRMIJcxQZ7/274HieU=";
      };
    }
  ];

  deps = with pkgs; [
    piper-tts
    mpv-unwrapped
    wl-clipboard
    socat
    jq
    libnotify
    yad
    gawk
    gnused
    gnugrep
    coreutils
    procps
  ];

  mk =
    name: file:
    pkgs.writeShellScriptBin name ''
      export PATH=${lib.makeBinPath deps}:$PATH
      export SPEAK_VOICE=${voice}/${voiceName}.onnx
      ${builtins.readFile file}
    '';
in
{
  home.packages = [
    (mk "speak" ./speak/speak.sh)
    (mk "speak-ctl" ./speak/speak-ctl.sh)
  ];
}
