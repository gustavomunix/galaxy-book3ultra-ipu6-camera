# Atribuições completas

Este repo é cola, patches de configuração e empacotamento. O trabalho
substancial é de terceiros, consumido dos upstreams (nada vendorizado
além do script MIT indicado):

| Componente | Autor / origem | Licença | Como entra aqui |
|---|---|---|---|
| libcamhal (HAL IPU6) | [intel/ipu6-camera-hal](https://github.com/intel/ipu6-camera-hal) | Apache-2.0 | Pacote do nixpkgs com patches de config |
| Driver PSYS (kernel) | [intel/ipu6-drivers](https://github.com/intel/ipu6-drivers) | GPL-2.0 | Pacote do nixpkgs (`boot.extraModulePackages`) |
| Bibliotecas AIQ + firmware | [intel/ipu6-camera-bins](https://github.com/intel/ipu6-camera-bins) | Proprietária Intel (redistribuição permitida nos termos do repo) | Pacote do nixpkgs; download na build |
| Plugin GStreamer | [intel/icamerasrc](https://github.com/intel/icamerasrc) | LGPL-2.1+ | Pacote do nixpkgs recompilado contra o HAL patcheado |
| Driver OV02C10 26 MHz, fix ipu-bridge | [Andycodeman/samsung-galaxy-book-linux-fixes](https://github.com/Andycodeman/samsung-galaxy-book-linux-fixes) | GPL-2.0 | Input de flake `samsung-fixes` (sem cópia local) |
| 3 fixes do HAL + `ov02c10-flip.py` | [aphesist/galaxy-book3-ultra-ipu6-camera](https://github.com/aphesist/galaxy-book3-ultra-ipu6-camera), [galaxy-book3-ultra-linux](https://github.com/aphesist/galaxy-book3-ultra-linux) | MIT | `patches/` (script copiado verbatim) e derivação Nix portada dos PKGBUILDs |
| Módulo `hardware.ipu6`, pacotes IPU6 | NixOS/nixpkgs contributors | MIT | Consumido do nixpkgs |
| Referências de análise (sem código usado) | [vitorpacheco/galaxy-book3-ultra-linux](https://github.com/vitorpacheco/galaxy-book3-ultra-linux) (driver DKMS, quirks, notas de WirePlumber), [diegovrocha/galaxy_book3_ultra](https://github.com/diegovrocha/galaxy_book3_ultra) (histórico do som no HDA legado) | — | Leitura e conferência de fatos |
| Fatos de hardware (amp, codec, tuning) | Exportação de drivers do próprio dono (`/home/gusmunix/Developer/Book3Ultra`, projeto local não publicado) | — | `docs/hardware.md` |

Código original deste repo (módulo NixOS, derivação, patches de
configuração gerados a partir dos XMLs da Intel, documentação):
MIT — ver [../LICENSE](../LICENSE) e [../NOTICE](../NOTICE).
