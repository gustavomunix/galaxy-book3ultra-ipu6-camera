# Instalação — NixOS

```nix
# flake.nix do seu sistema
inputs.galaxy-book3ultra-ipu6-camera.url =
  "github:gustavomunix/galaxy-book3ultra-ipu6-camera";

# módulos do host
imports = [ inputs.galaxy-book3ultra-ipu6-camera.nixosModules.default ];
```

Pré-requisitos: `nixpkgs.config.allowUnfree = true` (binários AIQ da
Intel), kernel ≥ 6.10, `x86_64-linux`. O módulo importa sozinho o
driver de 26 MHz e o quirk de rotação do
[Andycodeman](https://github.com/Andycodeman/samsung-galaxy-book-linux-fixes)
(input `samsung-fixes` deste flake) — não instale esses pedaços à mão.

Conferir depois do rebuild e reboot:

```sh
lsmod | grep -E "intel_ipu6_psys|ov02c10"
wpctl status          # Video → Built-in Front Camera
ls -l /dev/video50
```

Pacotes avulsos (debug): `nix build .#ipu6ep-camera-hal-book3ultra`
e `.#icamerasrc-ipu6ep-book3ultra`. `nix flake check` constrói os
dois e avalia um host de exemplo com o módulo importado.

Voltar ao SoftISP: remova o `imports` e reconstrua.
