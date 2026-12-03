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

Troca de pipeline no NixOS: ativar este módulo restringe os nós crus
do IPU6 a root (regras udev do `hardware.ipu6`), então o pipeline
`simple`/SoftISP do libcamera para de enumerar a câmera interna.
Webcams USB não são afetadas.
