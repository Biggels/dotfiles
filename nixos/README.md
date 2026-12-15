single computer (the desktop) at first

the goal is to get the desktop working for day-to-day projects and learning and basic gaming, and keep windows around in dual-boot for when i play games with friends that don't work right


note: i'm intentionally avoiding home-manager. the line is that nix is used to configure the system, and this dotfiles repo is used to manage user config files. 

## Fresh NixOS Install
>[!IMPORTANT]
>Secure Boot must be off

>[!TIP]
>If you tested your config on a different machine first, like a VM, use the same ISO on the new machine so you get the same nixpkgs version you were testing

Boot from the live ISO on the machine and set up the drive and initial config:
```sh
sudo -i

# IMPORTANT: identify the correct disk - check the FSTYPE and LABEL to make sure you're not targeting a Windows NTFS device
lsblk -o NAME,SIZE,MODEL,SERIAL,FSTYPE,LABEL

# make the GPT partition table with boot and root partitions
parted /dev/DISK -- mklabel gpt
parted /dev/DISK -- mkpart ESP fat32 1MB 1GB
parted /dev/DISK -- set 1 esp on
parted /dev/DISK -- mkpart root ext4 1GB 100%

# format with labels so we can refer to the partitions by name
# I'm using DISKp1/2 here as if it's an NVMe drive, but on a SATA drive it would just be DISK1/2
mkfs.fat -F 32 -n boot /dev/DISKp1
mkfs.ext4 -L nixos /dev/DISKp2

# Mount where the installer expects them
mount /dev/disk/by-label/nixos /mnt
mkdir -p /mnt/boot
mount -o umask=077 /dev/disk/by-label/boot /mnt/boot

# Detect the hardware and write starter config files
nixos-generate-config --root /mnt
```

Get the `configuration.nix` from the repo into `/mnt/etc/nixos` to replace the generated starter one:
```sh
nix-shell -p git
cd /tmp
git clone https://github.com/Biggels/dotfiles.git
cp dotfiles/nixos/configuration.nix /mnt/etc/nixos # replaces the one that's there
```

Install and set passwords
```sh
nixos-install
# it will ask to set the root password at the end - do that

# then run this to set the password for the user
nixos-enter --root /mnt -c 'passwd paperbugger'
```

Reboot into the installed OS on the hard drive.

Clone dotfiles properly and get the new hardware-configuration.nix into the repo:
```sh
ssh-keygen # copy this into Github
cd ~
git clone git@github.com:Biggels/dotfiles.git
cd dotfiles

stow --no-folding git # to get user.name and user.email set

cp /etc/nixos/hardware-configuration.nix nixos/hardware-configuration.nix # replaces the one that's there
git add nixos/hardware-configuration.nix
git commit -m "update hardware-configuration.nix for new machine"
git push
```

Now you have the correct `configuration.nix` and `hardware-configuration.nix` in the repo, so you can stow and rebuild:
```sh
mv /etc/nixos/configuration.nix ~/configuration-backup.nix
mv /etc/nixos/hardware-configuration.nix ~/hardware-configuration-backup.nix

sudo stow --target=/etc/nixos --no-folding nixos
sudo nixos-rebuild switch
```

Then you can stow the rest of the packages (see the root [README](../README.md)) so that user-side config is done.

## After the install:
- NVIDIA drivers
- partition games, format ext4 and call it games, reboot, then chown the mount point to my user
- test installing games to the games drive (can temporarily mount the windows E drive, games-win, from Dolphin to copy over any that are already there and then tell Steam to "install" them to save download time)
- turn off ssh
- test audio
- add Windows to boot menu
- get printing working
- test flakes to add nixfmt to the dotfiles dev environment
- then test a dev environment for workig with exercism cli
- then one for having chatgpt optimize llama.cpp/vllm/whatever for my hardware to see what tok/s we can get for qwen and inkling
- then one for boot.dev, start working on the RAG course
