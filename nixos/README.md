single computer (the desktop) at first

the goal is to get the desktop working for day-to-day projects and learning and basic gaming, and keep windows around in dual-boot for when i play games with friends that don't work right


note: i'm intentionally avoiding home-manager. the line is that nix is used to configure the system, and this dotfiles repo is used to manage user config files. 

## Fresh NixOS Install
>[!IMPORTANT]
>Secure Boot must be off

>[!IMPORTANT]
>Also, if you have a Windows drive on the same machine that you're going to dual-boot from, unplug it first so you can't accidentally wipe it

>[!TIP]
>If you tested your config on a different machine first, like a VM, use the same ISO on the new machine so you get the same nixpkgs version you were testing

Boot from the live ISO on the machine and set up the drive and initial config:
```sh
sudo -i

# IMPORTANT: identify the correct disk - check the FSTYPE and LABEL to make sure you're not targeting a Windows NTFS device
lsblk -o NAME,SIZE,MODEL,SERIAL,FSTYPE,LABEL,MOUNTPOINTS
# replace [DISK] in the commands below with the name from lsblk

# make the GPT partition table with boot and root partitions
# you'll get a message after each of these commands saying "Information: You may need to update /etc/fstab" - that's expected
# also, before the first command, if the disk isn't empty, you'll get a warning like "The existing disk label will be destroyed and all data on this disk will be lost. Do you want to continue?" - answer Yes if you're absolutely certain it's the right disk
parted /dev/[DISK] -- mklabel gpt
parted /dev/[DISK] -- mkpart ESP fat32 1MB 1GB
parted /dev/[DISK] -- set 1 esp on
parted /dev/[DISK] -- mkpart root ext4 1GB 100%

# check to make sure you see the new partitions, and to confirm their names to use below for [PART1] and [PART2]
lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINTS

# format with labels so we can refer to the partitions by name
# you'll get a warning about lowercase labels not working properly on some systems - that's fine
mkfs.fat -F 32 -n boot /dev/[PART1]
mkfs.ext4 -L nixos /dev/[PART2] # on an SSD, you'll see a message and a counter about discarding device blocks - that's expected

# check again, you should see FSTYPE and LABEL now on your two partitions
lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINTS

# Mount where the installer expects them
mount /dev/disk/by-label/nixos /mnt
mkdir -p /mnt/boot
mount -o umask=077 /dev/disk/by-label/boot /mnt/boot

# check again, now you should see mountpoints on those partitions
lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINTS

# Detect the hardware and write starter config files
nixos-generate-config --root /mnt
```
So at this point you have:
- on this machine:
  - ✅ a `hardware-configuration.nix` that matches this machine
  - ❌ a generated starter `configuration.nix`
- in the repo:
  - ❌ a `hardware-configuration.nix` from your previous testing machine
  - ✅ the proper `configuration.nix`
 
We want both places to have the new `hardware-configuration.nix` that we just generated but the configured `configuration.nix` from the repo, so we have to do some swapping around.

First, get the `configuration.nix` from the repo into `/mnt/etc/nixos` to replace the generated starter one:
```sh
nix-shell -p git # this puts us in a temp shell with git "installed" for the duration of the shell session
cd /tmp
git clone https://github.com/Biggels/dotfiles.git
cp dotfiles/nixos/configuration.nix /mnt/etc/nixos/configuration.nix # replaces the one that's there, which is what we want

# double check that it's actually your config
head /mnt/etc/nixos/configuration.nix
```

Install and set passwords
```sh
nixos-install
# it will ask to set the root password at the end - do that

# then run this to set the password for the user
nixos-enter --root /mnt -c 'passwd paperbugger' # or whatever the username is, if you've changed it
```

Reboot into the installed OS on the hard drive.

You'll be in a desktop environment now, so launch your terminal (Konsole, e.g.) and continue with setup:

First you'll need to generate your ssh key and get it into GitHub, so we can actually make changes to the repo, not just clone it
You could either sign into the browser and sign into GitHub and upload it manually, or you can use the gh cli, which is what we'll do here

```sh
ssh-keygen
nix-shell -p gh
GH_BROWSER=echo gh auth login # the GH_BROWSER=echo part just prints the url instead of opening the desktop browser
# Pick GitHub.com -> Login with web browser -> SSH -> upload existing public key -> give it a title, then open the url (github.com/login/device) on your phone, sign in to GitHub if you aren't already, and enter the one-time code it gave you in the terminal
# back on the desktop, you can press enter to print the url, and it should say Authentication complete and uploaded the SSH key to your GitHub account. test with:
ssh -T git@github.com
# and as long as it's working, log out of the gh cli with:
gh auth logout
# and then you can exit the temp shell with Ctrl + D
```

Then we want to clone dotfiles and get the new hardware-configuration.nix into the repo: 
```sh
cd ~
git clone git@github.com:Biggels/dotfiles.git
cd dotfiles

stow --no-folding git # to get user.name and user.email set - look for a symlink ~/.gitconfig to confirm it worked

cp /etc/nixos/hardware-configuration.nix nixos/hardware-configuration.nix # replaces the one that's there
git diff # confirm the changes
# if your previous hardware-configuration.nix is from a VM, then you may see a new import: modulesPath + "/installer/scan/not-detected.nix" - nix adds this on bare metal machines but not in VMs; that module enables non-free firmware as a safety net in case it missed a device that needs firmware
# and you actually might see this being used later in the diff to enable cpu microcode (hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;)
git add nixos/hardware-configuration.nix
git commit -m "update hardware-configuration.nix for new machine"
git push
```

Now you have the correct `configuration.nix` and `hardware-configuration.nix` in the repo, so you can stow so you have them both on the machine as well, and then rebuild to make sure it's working:
```sh
# The existing config files need to be gone for stow to work, you can delete them, but here we'll just move them just in case
sudo mv /etc/nixos/configuration.nix ~/configuration-backup.nix
sudo mv /etc/nixos/hardware-configuration.nix ~/hardware-configuration-backup.nix
ls /etc/nixos # to confirm they're gone

sudo stow --target=/etc/nixos --no-folding nixos
ls -l /etc/nixos # to confirm the symlinks are there
sudo nixos-rebuild switch
```

Then you can stow the rest of the packages (see the root [README](../README.md)) so that user-side config is done.

## After the install:
- [ ] set up LibreWolf
  - [ ] disable some of the more aggressive privacy/anonymity settings - consider creating a user overrides file for these, and adding it to the dotfiles
  - [ ]  turn on sync, sign in to Firefox, confirm extensions, etc. load in
  - [ ] sign in to Bitwarden
  - [ ] sign in email, github, claude, etc.
- [ ] NVIDIA drivers
- [ ] partition games, format ext4 and call it games, reboot, then chown the mount point to my user
- [ ] test installing games to the games drive (can temporarily mount the windows E drive, games-win, from Dolphin to copy over any that are already there and then tell Steam to "install" them to save download time)
- [ ] turn off ssh
- [ ] test audio
- [ ] add Windows to boot menu
- [ ] add NixOS to the BIOS boot menu
- [ ] get printing working
- [ ] add wl-clipboard
- [ ] logitech mouse mapping software? Solaar?
- [ ] bitwarden desktop, or just leave it in the browser? one cool thing is that the bitwarden desktop app can act as an SSH agent, so we could carry our keys (e.g. for GitHub) around to different machines instead of having to regenerate them all the time. might be worth checking out...though there is some value in ssh keys that are specific to a machine, instead of having just one for my user
- [ ] test flakes to add nixfmt to the dotfiles dev environment
- [ ] then test a dev environment for working with exercism cli
- [ ] then one for having chatgpt optimize llama.cpp/vllm/whatever for my hardware to see what tok/s we can get for qwen and inkling
- [ ] then one for boot.dev, start working on the RAG course
- [ ] synology drive sync client or mapping the drives directly
