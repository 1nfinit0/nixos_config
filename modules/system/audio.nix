# modules/system/audio.nix
{ config, pkgs, ... }:

let
  micToggle = pkgs.writeShellScriptBin "mic-toggle" ''
    CURRENT=$(${pkgs.pulseaudio}/bin/pactl get-source-port alsa_input.pci-0000_03_00.6.analog-stereo)
    if [ "$CURRENT" = "analog-input-headset-mic" ]; then
      ${pkgs.pulseaudio}/bin/pactl set-source-port alsa_input.pci-0000_03_00.6.analog-stereo analog-input-internal-mic
    else
      ${pkgs.pulseaudio}/bin/pactl set-source-port alsa_input.pci-0000_03_00.6.analog-stereo analog-input-headset-mic
    fi
  '';
in
{
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
  };

  services.pipewire.wireplumber.extraConfig."51-output-priorities" = {
    "monitor.alsa.rules" = [
      {
        matches = [
          {
            "node.name" = "alsa_output.pci-0000_03_00.6.analog-stereo";
          }
        ];

        actions.update-props = {
          "priority.session" = 1000;
        };
      }

      {
        matches = [
          {
            "node.name" = "alsa_output.usb-Burr-Brown_from_TI_USB_Audio_CODEC-00.analog-stereo-output";
          }
        ];

        actions.update-props = {
          "priority.session" = 900;
        };
      }
    ];
  };

  environment.systemPackages = with pkgs; [
    pulseaudio
    micToggle
  ];
}
