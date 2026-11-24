write_step "Setting up Rust..."

if ! command_exists rustup; then
  install_brew_formula rustup-init
  refresh_path
  if command_exists rustup-init && ! command_exists rustup; then
    write_step "Initializing rustup..."
    rustup-init -y --default-toolchain stable
    refresh_path
    write_ok "rustup initialized"
  fi
fi

if ! command_exists rustup; then
  write_warn "rustup is not available after install. Restart shell and re-run rust module."
  return
fi

write_step "Updating Rust stable toolchain..."
rustup update stable

default_toolchain="$(rustup default 2>/dev/null || true)"
if [[ "$default_toolchain" != *stable* ]]; then
  rustup default stable
  write_ok "Rust stable set as default"
else
  write_skip "Rust stable already default"
fi

installed_components="$(rustup component list --installed 2>/dev/null || true)"
for component in rust-analyzer clippy rustfmt; do
  if [[ "$installed_components" == *"$component"* ]]; then
    write_skip "Component $component already installed"
  else
    rustup component add "$component"
    write_ok "Component $component installed"
  fi
done

for tool in sccache cargo-nextest bacon taplo; do
  if command_exists "$tool"; then
    write_skip "$tool already available"
  else
    install_brew_formula "$tool"
  fi
done
install_cargo_binary cargo-upgrade cargo-edit --locked
