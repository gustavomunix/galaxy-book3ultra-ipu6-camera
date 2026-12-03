# Design — Câmera IPU6 (Intel AIQ) do Galaxy Book3 Ultra, repo público agnóstico

Data: 2026-12-03 · Status: aprovado pelo dono (diretiva da sessão) · Hardware: NP960XFH

## Problema

O Book3 Ultra (OV02C10 sobre IPU6 `ipu6ep`/Raptor Lake, via IVSC) só
funcionava no Linux pelo ISP de software do libcamera (pipeline
`simple`/SoftISP): imagem lavada, com grão, e CPU no debayer. O
pipeline que o Windows usa — PSYS + AIQ 3A da Intel via libcamhal —
existia em repos separados por distro (PKGBUILDs de Arch do aphesist,
módulo `hardware.ipu6` do NixOS sem os ajustes deste notebook), sem um
lugar único, documentado e reutilizável em qualquer distro.

## Decisões

1. **Repo público e agnóstico de distro.** Nix é um caminho entre
   três (NixOS, Arch, genérico). O conhecimento (fatos de hardware,
   patches, troubleshooting) vive em `docs/` e `patches/`, sem
   depender de gerenciador de pacotes.
2. **Metodologia Superpowers.** Este spec precede o código; o plano de
   implementação fica em `docs/superpowers/plans/`. Mudanças futuras
   seguem o mesmo rito (spec → plano → implementação → verificação).
3. **Não vendorizar binários nem código de terceiros.** Intel
   (hal/drivers/bins/icamerasrc) e Andycodeman (driver 26 MHz,
   ipu-bridge) são consumidos dos upstreams; os fixes do aphesist
   entram como patches/scripts com atribuição (MIT). Ver `NOTICE`.
4. **Saída única e estável:** `/dev/video50` fixo (v4l2loopback),
   nome `Built-in Front Camera`, 1920×1080 NV12 — qualquer app
   V4L2/PipeWire enxerga, inclusive navegadores.
5. **Verificação no build, não na confiança.** Cada patch aplicado por
   Nix tem `grep -q` correspondente; se o upstream mudar o XML, o
   build falha em vez de instalar uma câmera torta em silêncio.
6. **Reversível.** No NixOS, remover um `imports` volta ao SoftISP.
   Nas demais distros, os patches são `patch -p1` comuns.

## Arquitetura

Sensor OV02C10 → driver 26 MHz (Andycodeman) → PSYS kernel
(intel/ipu6-drivers) → libcamhal + bins AIQ (Intel, HAL com os 3 fixes)
→ icamerasrc (GStreamer) → v4l2-relayd → /dev/video50 → PipeWire/apps.
Detalhe em `docs/architecture.md`; fatos em `docs/hardware.md`.

## Escopo / não-objetivos

- Não substitui o som (SOF já funciona neste modelo) nem trata de
  outros modelos (Book4/5 têm IPU/amps diferentes).
- Não usa o pipeline handler IPU6 do libcamera (fork do kervel): o
  relay V4L2 é o caminho suportado pelo NixOS hoje; fica registrado
  como alternativa futura em `docs/architecture.md`.
- Só `x86_64-linux`.

## Verificação

- `nix flake check`: build do HAL + icamerasrc e eval de um host de
  exemplo que importa o módulo.
- Nesta máquina (NixOS): eval do host real com o módulo, drvPath
  conferido, pacotes construídos do zero.
- Arch/genérico: roteiros documentados a partir dos repos testados
  pelos autores originais; marcados como não testados aqui.
