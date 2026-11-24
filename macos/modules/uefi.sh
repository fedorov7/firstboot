write_step "Installing UEFI, QEMU, and firmware tooling..."

uefi_formulas=(
  nasm
  qemu
  llvm
  mtools
  dosfstools
  acpica
  bloaty
  binwalk
)

for formula in "${uefi_formulas[@]}"; do
  install_brew_formula_optional "$formula"
done
