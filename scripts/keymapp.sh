#!/usr/bin/env bash

install_keymapp() (
  local arch version=2.2.1 status installed_version work package
  local checksum=8edd7aff98fb51dc1f0aba2f489c60943420eb91ba2fc44ab8110cc058ad3939
  arch="$(dpkg --print-architecture)" || return 1
  if [[ "$arch" != amd64 ]]; then
    echo "Skipping Keymapp: ZSA's Linux package requires amd64."
    return 0
  fi

  echo
  echo "== Installing ZSA Keymapp =="
  read -r status installed_version < <(
    dpkg-query -W -f='${db:Status-Status} ${Version}\n' keymapp 2>/dev/null
  ) || true
  if [[ "$status" == installed ]] && dpkg --compare-versions "$installed_version" ge "$version"; then
    echo "Keymapp $installed_version is already installed."
  else
    work="$(mktemp -d)" || return 1
    trap 'rm -rf -- "$work"' EXIT
    chmod 0755 "$work" || return 1
    package="$work/Keymapp_${version}_amd64.deb"
    curl -fsSL --retry 3 "https://downloads.zsa.io/files/keymapp/$version/${package##*/}" \
      -o "$package" || return 1
    printf '%s  %s\n' "$checksum" "$package" | sha256sum -c - || return 1
    sudo apt install -y "$package" || return 1
  fi

  sudo install -D -m 0644 "$DOTFILES_DIR/system/50-zsa.rules" \
    /etc/udev/rules.d/50-zsa.rules || return 1
  sudo udevadm control --reload-rules || return 1
  echo "Reconnect your keyboard to apply the Keymapp USB rules."
)
