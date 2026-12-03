# Arquitetura do pipeline

```
OV02C10 (26 MHz, flip H+V)
   │  driver ov02c10 fora da árvore (Andycodeman)
   ▼
IPU6 PSYS (kernel)  intel-ipu6-psys  ← intel/ipu6-drivers (GPL-2.0)
   │  firmware + libs AIQ (ipu6-camera-bins, proprietárias Intel)
   ▼
libcamhal (userspace)  ← intel/ipu6-camera-hal (Apache-2.0)
   │  config ipu6ep com os 3 fixes deste repo (patches/)
   ▼
icamerasrc (GStreamer)  ← intel/icamerasrc (LGPL-2.1+)
   ▼
v4l2-relayd ──► /dev/video50 fixo "Built-in Front Camera" (NV12 1080p)
   ▼
PipeWire ──► Firefox/Chromium/Meet/OBS/…
```

Por que relay V4L2 e não libcamera direto: o HAL da Intel fala com
apps via `icamerasrc`; o NixOS já traz o caminho suportado
(`hardware.ipu6` + `v4l2-relayd`). O número fixo (50) mantém estáveis
os nomes de nó do PipeWire — e as permissões de câmera que os
navegadores gravam por dispositivo sobrevivem a reboots.

Alternativa conhecida (não usada): o pipeline handler IPU6 do
libcamera (branch do kervel, usado pelo aphesist no Arch) expõe a
câmera como nó libcamera nativo no PipeWire, sem loopback. Exige um
fork do libcamera substituindo o do sistema; quando esse handler
entrar no libcamera upstream, este repo deve migrar e aposentar o
relay. Até lá, o relay é o caminho com manutenção upstream.

## Decisão: relay × handler libcamera (2026-12-03)

Os dois transportes usam **o mesmo processamento** (PSYS + HAL/AIQ da
Intel, com os mesmos três fixes deste repo) e disputam o mesmo
sensor: são alternativas excludentes, não complementares. Ligar os
dois ao mesmo tempo é briga pelo dispositivo. O que serve aos dois é
a camada de fixes (`patches/`), reutilizável sem mudança.

| Dimensão | Relay V4L2 (escolhido) | Handler libcamera (fork) |
|---|---|---|
| Processamento AIQ | Intel HAL | Intel HAL (idêntico) |
| Integração | `/dev/video50` V4L2 | nó libcamera nativo |
| Latência/cópias | relay GStreamer no meio | direto, menor |
| Manutenção | módulo `hardware.ipu6` do NixOS | fork a cada release do libcamera |
| Risco | baixo, reversível (`--rollback`) | substitui o libcamera do sistema |

Fomos conservadores **só no transporte**, de propósito: o libcamera
0.8.0 do nixpkgs (conferido nesta data) traz apenas os IPAs `ipu3` e
`softisp`, sem handler IPU6 — o caminho "moderno" ainda é um fork
fora da árvore, sem prova nesta máquina. A qualidade de imagem, que
é o objetivo, é a mesma nos dois.

**Gatilho de migração:** quando o handler IPU6 entrar no libcamera
upstream (e no nixpkgs), aposentar o relay, manter HAL e patches
intactos e expor a câmera via `LIBCAMERA_PIPELINES_MATCH_LIST`.
Registrar a troca como novo spec em `docs/superpowers/specs/`.

Troca de pipeline no NixOS: ativar este módulo restringe os nós crus
do IPU6 a root (regras udev do `hardware.ipu6`), então o pipeline
`simple`/SoftISP do libcamera para de enumerar a câmera interna.
Webcams USB não são afetadas.
