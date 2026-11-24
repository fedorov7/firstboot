#!/usr/bin/env python3
"""Exercise config preservation and repeat provisioning without installing packages."""
import os
from pathlib import Path
import re
import subprocess
import tempfile

import yaml


ROOT = Path(__file__).resolve().parents[2]


def run(command, **kwargs):
    result = subprocess.run(command, text=True, capture_output=True, **kwargs)
    assert result.returncode == 0, result.stdout + result.stderr
    return result.stdout


def provision_arch(directory, origin):
    home = directory / "arch"
    config = home / ".config/nvim"
    tasks = yaml.safe_load((ROOT / "roles/neovim/tasks/main.yml").read_text())
    playbook = directory / "neovim.yml"
    playbook.write_text(yaml.safe_dump([{
        "hosts": "localhost",
        "gather_facts": False,
        "tags": ["neovim"],
        "vars": {
            "user_home": str(home),
            "astronvim_repo": str(origin),
            "neovim_cleanup_paths": [str(config)],
        },
        "tasks": [task for task in tasks if "community.general.pacman" not in task],
    }]))

    def apply():
        return run(
            ["ansible-playbook", "-i", "localhost,", "-c", "local", str(playbook), "--tags", "neovim"],
            env={**os.environ, "ANSIBLE_LOCAL_TEMP": str(directory / "ansible")},
        )

    check_configurations(home / ".config/nvim", apply)


def provision_macos(directory, origin):
    config_root = directory / "macos-config"
    env = {
        **os.environ,
        "XDG_CONFIG_HOME": str(config_root),
        "ASTRONVIM_REPO": str(origin),
        "FORCE_NEOVIM_CLEANUP": "0",
    }
    script = """
install_brew_formula() { :; }
write_step() { :; }
write_ok() { :; }
write_warn() { printf '%s\\n' "$*"; }
source "$1"
"""

    def apply():
        return run(["bash", "-ec", script, "neovim-test", str(ROOT / "macos/modules/neovim.sh")], env=env)

    check_configurations(config_root / "nvim", apply)


def check_configurations(config, apply):
    config.mkdir(parents=True)
    user_config = config / "init.lua"
    user_config.write_text("-- existing user configuration\n")
    apply()
    assert user_config.read_text() == "-- existing user configuration\n"
    assert not (config / ".git").exists()

    config.rename(config.with_name("nvim-user"))
    apply()
    assert (config / ".git").is_dir()
    assert (config / "init.lua").read_text() == "-- managed configuration\n"
    head = run(["git", "-C", str(config), "rev-parse", "HEAD"])
    repeat = apply()
    assert run(["git", "-C", str(config), "rev-parse", "HEAD"]) == head
    if "PLAY RECAP" in repeat:
        assert re.search(r"changed=0\s", repeat), repeat


with tempfile.TemporaryDirectory(prefix="firstboot-neovim-") as temp:
    directory = Path(temp)
    origin = directory / "origin"
    run(["git", "init", "-b", "main", str(origin)])
    (origin / "init.lua").write_text("-- managed configuration\n")
    run(["git", "add", "init.lua"], cwd=origin)
    run(["git", "-c", "user.name=Firstboot Test", "-c", "user.email=test@example.invalid",
         "-c", "commit.gpgsign=false", "-c", "core.hooksPath=/dev/null", "commit", "-m", "fixture"], cwd=origin)
    provision_arch(directory, origin)
    provision_macos(directory, origin)
    print("Neovim preserves existing configuration and is idempotent after cloning")
