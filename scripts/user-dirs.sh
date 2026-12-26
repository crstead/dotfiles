#!/usr/bin/env bash

configure_user_dirs() {
  echo
  echo "== Configuring user directories =="

  local name source target
  for name in Documents Downloads; do
    source="$HOME/$name"
    target="$HOME/${name,,}"

    if [[ -e "$source" || -L "$source" ]]; then
      if [[ ! -d "$source" || -e "$target" || -L "$target" ]]; then
        echo "ERROR: Cannot rename $source to $target; resolve the directory conflict first."
        return 1
      fi
    elif [[ ( -e "$target" || -L "$target" ) && ! -d "$target" ]]; then
      echo "ERROR: $target is not a directory."
      return 1
    fi
  done

  for name in Documents Downloads; do
    source="$HOME/$name"
    target="$HOME/${name,,}"
    if [[ -d "$source" ]]; then
      mv -T --no-clobber -- "$source" "$target" || return 1
      if [[ -e "$source" || -L "$source" ]]; then
        echo "ERROR: $source could not be renamed to $target."
        return 1
      fi
    else
      mkdir -p -- "$target" || return 1
    fi
  done

  mkdir -p -- "${XDG_CONFIG_HOME:-$HOME/.config}" || return 1
  xdg-user-dirs-update --set DOCUMENTS "$HOME/documents" || return 1
  xdg-user-dirs-update --set DOWNLOAD "$HOME/downloads" || return 1
}
