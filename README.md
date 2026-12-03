# Galaxy Book3 Ultra — câmera IPU6 (Intel AIQ) no Linux

A webcam interna do **Samsung Galaxy Book3 Ultra (NP960XFH)** — sensor
OmniVision OV02C10 sobre Intel IPU6 (`ipu6ep`, Raptor Lake) via IVSC —
rodando pelo **pipeline de imagem da Intel (PSYS + AIQ 3A / libcamhal)**,
o mesmo tipo de processamento que o Windows usa, em vez do ISP por
software (SoftISP/simple) do libcamera.

Resultado: contraste e nível de preto reais, muito menos grão, frame
rate cheio — exposto como `/dev/video50` fixo chamado
**Built-in Front Camera**, utilizável por qualquer app V4L2/PipeWire
(Firefox, Chromium, Meet, OBS, Zoom…).

Repo **agnóstico de distro**: o conhecimento (fatos de hardware,
patches portáteis, troubleshooting) serve para qualquer Linux; o NixOS
é só o caminho mais curto. Metodologia Superpowers: design em
[docs/superpowers/specs](docs/superpowers/specs), plano em
[docs/superpowers/plans](docs/superpowers/plans) — leia o spec antes
de mexer no código.

> English summary at the bottom.

## Por onde começo?

| Sua distro | Caminho |
|---|---|
| NixOS | Um `imports` — [docs/install-nixos.md](docs/install-nixos.md) |
| Arch | PKGBUILDs testados do aphesist — [docs/install-arch.md](docs/install-arch.md) |
| Qualquer outra | Roteiro manual com os patches daqui — [docs/install-generic.md](docs/install-generic.md) |

## NixOS (um import)

```nix
inputs.galaxy-book3ultra-ipu6-camera.url =
  "github:gustavomunix/galaxy-book3ultra-ipu6-camera";
# módulos do host:
imports = [ inputs.galaxy-book3ultra-ipu6-camera.nixosModules.default ];
```

Pré-requisitos: `nixpkgs.config.allowUnfree = true` (binários AIQ da
Intel), kernel ≥ 6.10, `x86_64-linux`. Conferir: `wpctl status` →
**Built-in Front Camera**, `ls -l /dev/video50`.

## Documentação

- [docs/hardware.md](docs/hardware.md) — fatos do NP960XFH (clock de
  26 MHz, porta CSI-2 0, tuning, IVSC; e o som, que **não** precisa
  de fix neste modelo)
- [docs/architecture.md](docs/architecture.md) — o pipeline, camada a
  camada, e por que relay V4L2
- [docs/install-nixos.md](docs/install-nixos.md) ·
  [docs/install-arch.md](docs/install-arch.md) ·
  [docs/install-generic.md](docs/install-generic.md)
- [docs/troubleshooting.md](docs/troubleshooting.md) — sintomas,
  causas e checagens
- [docs/attributions.md](docs/attributions.md) — créditos completos

## Os três fixes (qualquer distro)

Em [patches/](patches), portáteis (`patch -p1` + um script Python):

1. `0001-libcamhal-profile-ov02c10-csi-port-0.patch` — o perfil da
   Intel não lista a porta CSI-2 0 deste notebook; sem ele o HAL nem
   detecta o sensor.
2. `0002-ov02c10-tuning-1sg204n3.patch` — tuning `1SG204N3` em vez do
   default `1BG203N3` no primeiro `<Sensor>`.
3. `ov02c10-flip.py` — flip H+V do próprio sensor (montado de cabeça
   para baixo; o HAL ignora o `rotation=180` do driver).

No caminho Nix eles são aplicados na derivação do HAL com `grep -q`
de verificação: se o upstream mudar o XML, o build falha em vez de
instalar câmera torta em silêncio.

## Atribuições

Intel (hal/drivers/bins/icamerasrc), aphesist (os três fixes e o
script de flip, MIT), Andycodeman (driver de 26 MHz e ipu-bridge),
NixOS/nixpkgs (`hardware.ipu6` e pacotes) — tabela completa em
[docs/attributions.md](docs/attributions.md) e [NOTICE](NOTICE).
Código próprio deste repo: MIT ([LICENSE](LICENSE)).

## English summary

Distro-agnostic documentation and patches to run the Samsung Galaxy
Book3 Ultra (NP960XFH) OV02C10 webcam through Intel's IPU6 AIQ
pipeline (PSYS + libcamhal) instead of libcamera's software ISP, with
a complete one-import NixOS module (`nix/`), portable HAL config
patches (`patches/`), and install guides for NixOS, Arch and generic
distros (`docs/`). Design and plan follow the Superpowers
methodology in `docs/superpowers/`.
