# Basic Configs

Two starter configs with the same settings: `vimrc` for Vim and `init.lua` for Neovim.
They only change options - no plugins.

## Install

```bash
# Vim
cp vimrc ~/.vimrc

# Neovim
mkdir -p ~/.config/nvim
cp init.lua ~/.config/nvim/init.lua
```

Or try one without installing:

```bash
vim  -u configs/vimrc    lessons/day-01-escape-and-modes/coding/practice.js
nvim -u configs/init.lua lessons/day-01-escape-and-modes/coding/practice.js
```

## The same setting, three ways

| What                 | Type it in Vim/Neovim  | `.vimrc`             | `init.lua`                    |
|----------------------|------------------------|----------------------|-------------------------------|
| Line numbers         | `:set number`          | `set number`         | `vim.opt.number = true`       |
| Relative numbers     | `:set relativenumber`  | `set relativenumber` | `vim.opt.relativenumber = true` |
| Tab width 4          | `:set tabstop=4`       | `set tabstop=4`      | `vim.opt.tabstop = 4`         |
| Indent width 4       | `:set shiftwidth=4`    | `set shiftwidth=4`   | `vim.opt.shiftwidth = 4`      |
| Spaces, not tabs     | `:set expandtab`       | `set expandtab`      | `vim.opt.expandtab = true`    |
| `jj` leaves insert mode | `:inoremap jj <Esc>` | `inoremap jj <Esc>`  | `vim.keymap.set("i", "jj", "<Esc>")` |
| Turn an option off   | `:set nonumber`        | `set nonumber`       | `vim.opt.number = false`      |

Typing `:set ...` changes the setting only until you quit. Putting it in the config makes it stick.

## Handy commands

```vim
:set number?          " show the current value of an option
:set tabstop?
:help 'tabstop'       " read what an option does
:e $MYVIMRC           " open your config file (works in both)
:source $MYVIMRC      " reload it without restarting
:retab                " convert existing tabs in the file to spaces (with expandtab on)
```

## Tabs vs spaces in short

- `tabstop` - how wide a real tab character is drawn.
- `shiftwidth` - how far `>>`, `<<` and auto-indent move.
- `expandtab` - pressing Tab inserts spaces instead of a tab character.

Keep `tabstop`, `shiftwidth` and `softtabstop` the same number and you won't get surprises.
For 2-space languages (YAML, JS, HTML) change all three to 2.
