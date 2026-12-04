{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # --- 1. Загрузчик и параметры ядра ---
  # Если при установке выбрали GRUB, оставьте свою секцию загрузчика вместо systemd-boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Обязательные параметры ядра для NVIDIA + Wayland
  boot.kernelParams = [
    "nvidia-drm.modeset=1"
    "nvidia-drm.fbdev=1"
  ];

  # --- 2. Сеть, время, локаль ---
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Almaty"; # Поменяйте, если нужно
  i18n.defaultLocale = "en_US.UTF-8";

  # --- 3. Графика: Intel Alder Lake + NVIDIA RTX 3050 ---
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    # Аппаратное декодирование видео на Intel (для плавного видео в Firefox)
    extraPackages = with pkgs; [
      intel-media-driver
      libvdpau-va-gl
    ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;

    # Для RTX 3050 (Ampere) в режиме offload экономит батарею и усыпляет дискретку в простое
    powerManagement.enable = true;
    powerManagement.finegrained = true;

    # Для RTX 30xx рекомендуется открытый модуль ядра; если вдруг будут сбои — поменяйте на false
    open = true;

    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    # Гибридная графика ноутбука (ваши точные Bus ID)
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true; # Даёт команду `nvidia-offload` для запуска на RTX 3050
      };
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # --- 4. Вход (SDDM) и Hyprland ---
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # Порталы для корректной работы шаринга экрана, ссылок и диалогов файлов
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1"; # Нативный Wayland для Electron/Chromium (включая Zed/браузеры)
  };

  # --- 5. Файловый менеджер Thunar (монтирование флешек и превью) ---
  programs.thunar.enable = true;
  services.gvfs.enable = true;    # Корзина, флешки, сетевые диски в Thunar
  services.tumbler.enable = true; # Миниатюры картинок и видео

  # --- 6. Звук (PipeWire), Bluetooth и SSH ---
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  hardware.bluetooth.enable = true;

  # Раскомментируйте строчку ниже, если нужно подключаться к ЭТОМУ ноутбуку по SSH:
  # services.openssh.enable = true;

  # --- 7. Пользователь ---
  # Замените "user" на ваше имя пользователя
  users.users.Ilkham = {
    isNormalUser = true;
    description = "User";
    extraGroups = [ "networkmanager" "wheel" "video" ];
  };

  # --- 8. Пакеты ---
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    # База для Hyprland (терминал, панель, меню запуска, уведомления, яркость)
    kitty
    waybar
    wofi
    dunst
    libnotify
    swww
    grim
    slurp
    wl-clipboard
    networkmanagerapplet
    pavucontrol
    brightnessctl

    # Ваши программы и инструменты разработки
    firefox
    zed-editor # В Nixpkgs редактор Zed называется именно zed-editor
    neovim
    git
    openssh
    python3
    jdk        # Текущая LTS-версия Java (OpenJDK)
    btop
    wget
    pciutils
  ];

  # Шрифты (чтобы иконки в Waybar, btop и Neovim отображались без квадратиков)
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-color-emoji
  ];

  # ВАЖНО: оставьте здесь ту версию, которая была в вашем исходном configuration.nix
  system.stateVersion = "24.11";
}
