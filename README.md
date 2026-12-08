# Dotfiles

This is a collection of dotfiles that I use. Configurations currently included are:

- vim
- git
- zsh
- screen
- vscode

To install, run the `setup.sh` script. This will create a symlink for the `.cext` dir and add managed regions to your `.zshrc` and `.vimrc` files sourcing the extensions.

Managed regions will look something like this:

```sh
# MANAGED BY wuguishifu/dotfiles START
...
# MANAGED BY wuguishifu/dotfiles END
```

As long as the start and end comment are unchanged, the `setup.sh` script is idempotent and can be ran if any updates are needed.

## Windows

Run `powershell -ExecutionPolicy Bypass -File win\setup.ps1`. This adds `win\aliases.cmd` to the cmd `AutoRun` registry value and adds a managed region to your PowerShell profiles (Windows PowerShell and PowerShell 7) that dot-sources `win\Profile.ps1`. It is also idempotent.
