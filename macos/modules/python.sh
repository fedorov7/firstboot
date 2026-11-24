write_step "Setting up Python via uv..."

install_brew_formula uv
install_brew_formula ruff
install_brew_formula ty

if ! command_exists uv; then
  write_warn "uv not found in PATH after install. Restart shell and re-run."
  return
fi

write_step "Ensuring Python $PYTHON_VERSION via uv..."
uv python install "$PYTHON_VERSION"

uv_tools=(
  pyright
  mypy
  black
  pytest
  pre-commit
  tox
  nox
  ipython
)

for tool in "${uv_tools[@]}"; do
  if command_exists "$tool"; then
    write_skip "$tool already available"
  else
    write_step "Installing $tool via uv tool..."
    uv tool install "$tool"
    write_ok "$tool installed"
  fi
done
