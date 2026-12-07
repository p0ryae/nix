{
  config,
  lib,
  inputs,
  modulesPath,
  pkgs,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    inputs.mesa-git-nix.nixosModules.default
  ];
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "rtsx_pci_sdmmc"
    "lz4"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];
  boot.kernelParams = [
    "nvme.noacpi=1"
    "hibernate.compressor=lz4"
  ];
  boot.initrd.luks.devices."cryptroot".crypttabExtraOpts = [
    "tpm2-device=auto"
    "tpm2-pcrs=7"
    "tpm2-pin=yes"
    "tpm2-measure-pcr=yes"
    "no-read-workqueue"
    "no-write-workqueue"
  ];
  boot.blacklistedKernelModules = [ "cros-usbpd-charger" ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  nixpkgs = {
    overlays = [
      inputs.mesa-git-nix.overlays.default
    ];
  };
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.bluetooth.enable = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;

    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
      intel-compute-runtime
    ];
  };
  mesa-git = {
    enable = true;
    drivers = [
      "intel"
    ];
  };
  hardware.acpilight.enable = lib.mkDefault true;

  services.udev.extraRules = ''
    # Fix headphone noise when on powersave
    # https://community.frame.work/t/headphone-jack-intermittent-noise/5246/55
    SUBSYSTEM=="pci", ATTR{vendor}=="0x8086", ATTR{device}=="0xa0e0", ATTR{power/control}="on"

    # Disable the touchpad as a wake source to prevent the laptop from hotbagging
    # https://www.reddit.com/r/framework/comments/1xz1qo8/fw_13_pro_linux_disable_the_touchpad_as_a_wake/
    ACTION=="add|bind", SUBSYSTEM=="i2c", KERNEL=="i2c-PIXA3854:00", TEST=="power/wakeup", ATTR{power/wakeup}="disabled"
  '';

  services.fprintd.enable = true;

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
  };

  services.scx-loader.config = {
    default_sched = lib.mkForce "scx_bpfland";

    scheds.scx_bpfland = {
      auto_mode = lib.mkForce [
        "--primary-domain"
        "auto"
        "--preferred-idle-scan"
      ];
    };
  };

  services.thermald.enable = true;

  services.pipewire = {
    extraLv2Packages = [
      pkgs.lsp-plugins
      pkgs.calf
    ];
  };

  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "3h";
  };

  # swapDevices = [
  #   {
  #     device = "/swapfile";
  #     size = 32 * 1024;
  #   }
  # ];

  zramSwap.enable = lib.mkForce false;

  environment.systemPackages = with pkgs; [
    fw-ectool
    framework-tool
  ];

  security.wrappers.btop = {
    source = "${pkgs.btop}/bin/btop";
    capabilities = "cap_perfmon=ep";
    owner = "root";
    group = "root";
  };

  home-manager.sharedModules = [
    {
      wayland.windowManager.sway.config = {
        startup = [
          { command = "${pkgs.wl-gammactl}/bin/wl-gammactl -c 1.0 -b 1.0 -g 0.85"; }
        ];
        output."eDP-1" = {
          scale = "1.5";
          color_profile = lib.mkForce "icc ${./BOE0CB4.icm}";
        };
      };

      xdg.configFile = {
        "pipewire/pipewire.conf.d/Dolby_Balanced.conf".source = ./dolby/Dolby_Balanced.conf;
        "pipewire/pipewire.conf.d/Dolby_Balanced.irs".source = ./dolby/Dolby_Balanced.irs;
        "wireplumber/wireplumber.conf.d/90-speaker-tuning-port.conf".source =
          ./dolby/90-speaker-tuning-port.conf;
      };

      xdg.dataFile."wireplumber/scripts/speaker-tuning-port.lua".source = ./dolby/speaker-tuning-port.lua;
    }
  ];
}
