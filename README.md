# dotfiles

## How to use
### Prerequisites
- `git` and `stow` installed
- An SSH key on the machine that's added to your Github settings
- `git config --global user.name` and `git config --global user.email` set

### Clone
```sh
cd ~
git clone git@github.com:Biggels/dotfiles.git
cd dotfiles
```
### Stow
```sh
stow --no-folding claude
```
```sh
stow ncspot
```
```sh
stow --no-folding emacs
```
```sh
sudo stow --target=/etc/nixos nixos
```

### NixOS
A fresh NixOS install on a new computer has a couple of extra steps to get up and running, since you won't have your `configuration.nix` with all your packages and settings until you stow, and you need to get the correct hardware-configuration file in place.
- `ssh-keygen` and add the public key to your Github settings
- `nix-shell -p git stow` so you have those packages available in a temporary shell
- move or delete `/etc/nixos/configuration.nix` to make room for the one we're about to stow
- TODO: need to clarify how hardware-configuration.nix will work on a fresh computer...configuration.nix will come from the dotfiles, but hardware-configuration.nix will have been generated upon NixOS install on the new computer, right? So that actually needs to be moved into the dotfiles? update this section when I've run my install on my physical computer so I can write down exactly the order of events
- run the stow command
- `sudo nixos-rebuild switch`
- exit your temporary shell because you don't need it anymore, now you should have git and stow from configuration.nix



> [!IMPORTANT]
> Remember to come back to this repo to commit and push any changes you make to these config files.

## How stow works
### Basics
Each top-level folder within this dotfiles directory (`ncspot`, `nixos`, etc.) is one of our stow "packages". Everything inside the package's folder is what gets "stowed" when we stow a particular package. 

The "stow directory" is the folder where stow will look for "packages". It defaults to the current directory, so we usually want to run stow from this dotfiles directory so it will find our packages here. If you're running stow from somewhere else, you can specify the stow directory with `--dir=DIR`.

A "target directory" is a place somewhere else on the filesystem where we want to "stow" our packages. Defaults to the parent of the stow directory, so if we clone dotfiles into our home folder and run stow from `~/dotfiles`, then `~` will be the default target directory.

When we `stow some-package`, it looks for a folder in the stow directory that matches the package name we gave. It then creates symlinks in the target directory that point back to the actual files and folders *inside* that package folder. It won't symlink folders that already exist. For example, `stow ncspot` won't create a symlink for `~/.config` because that folder already exists even on a fresh install, but it will create a symlink pointing `~/.config/ncspot` to `~/dotfiles/ncspot/.config/ncspot`.

It has a default ignore list that includes things like `.git`, `.gitignore`, and `README.*` and `LICENSE.*` at the top level of a package, so it won't stow those. You can replace that list with a `.stow-local-ignore` file inside the package directory.

Stow won't overwrite existing files, so if a file you're trying to stow already exists (like `configuration.nix` or `hardware-configuration.nix`), you need to delete or move them first.

When you delete a stowed package with `stow --delete some-package`, it goes through the target directory and removes every symlink it finds that points back to inside that package's folder. So it won't remove any existing folders or any other symlinks that point elsewhere.

### Folding
By default stow will try to create as few symlinks as possible, meaning it will create symlinks that point to entire folders within the package directory if it can, i.e. if that folder doesn't already exist in the target directory, so it can avoid creating individual symlinks for all the children.

<details>
  <summary>This example from the manual is a good illustration if you need more detail:</summary>
  
>For example, suppose that no packages have yet been installed in
‘/usr/local’; it’s completely empty (except for the ‘stow’ subdirectory,
of course).  Now suppose the Perl package is installed.  Recall that it
includes the following directories in its installation image: ‘bin’;
‘info’; ‘lib/perl’; ‘man/man1’.  Rather than creating the directory
‘/usr/local/bin’ and populating it with symlinks to
‘../stow/perl/bin/perl’ and ‘../stow/perl/bin/a2p’ (and so on), Stow
will create a single symlink, ‘/usr/local/bin’, which points to
‘stow/perl/bin’.  In this way, it still works to refer to
‘/usr/local/bin/perl’ and ‘/usr/local/bin/a2p’, and fewer symlinks have
been created.  This is called “tree folding”, since an entire subtree is
“folded” into a single symlink.
>
>   To complete this example, Stow will also create the symlink
‘/usr/local/info’ pointing to ‘stow/perl/info’; the symlink
‘/usr/local/lib’ pointing to ‘stow/perl/lib’; and the symlink
‘/usr/local/man’ pointing to ‘stow/perl/man’.
>
>   Now suppose that instead of installing the Perl package into an empty
target tree, the target tree is not empty to begin with.  Instead, it
contains several files and directories installed under a different
system-administration philosophy.  In particular, ‘/usr/local/bin’
already exists and is a directory, as are ‘/usr/local/lib’ and
‘/usr/local/man/man1’.  In this case, Stow will descend into
‘/usr/local/bin’ and create symlinks to ‘../stow/perl/bin/perl’ and
‘../stow/perl/bin/a2p’ (etc.), and it will descend into ‘/usr/local/lib’
and create the tree-folding symlink ‘perl’ pointing to
‘../stow/perl/lib/perl’, and so on.  As a rule, Stow only descends as
far as necessary into the target tree when it can create a tree-folding
symlink.  However, this behaviour can be changed via the ‘--no-folding’
option;
</details>

This can sometimes be an issue with some applications (like emacs) that store generated files in their config folders. If you stow on a fresh install where you haven't launched the application yet, that application's config folder won't exist yet, so stow will create that folder itself as a symlink. Then when you launch the application and it writes files into that folder, because it's a symlink it's actually writing files into dotfiles, which we don't want. With those applications you can use the `--no-folding` option to force stow to create real folders for everything and only symlink individual files.
