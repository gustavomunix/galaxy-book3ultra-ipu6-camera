# Troubleshooting

| Sintoma | Causa provável | Checagem / saída |
|---|---|---|
| Câmera nem aparece em lugar nenhum | Driver do sensor recusou o probe (clock) | `dmesg \| grep -i ov02c10` → `external clock 26000000 is not supported` = falta o driver de 26 MHz |
| Aparece no `cam -l` mas imagem de cabeça para baixo | Flip não aplicado no HAL | Conferir `V4L2_CID_VFLIP` no `sensors/ov02c10-uf.xml` instalado (patch 3); no caminho SoftISP, conferir o quirk do ipu-bridge |
| HAL não detecta o sensor | Perfil sem a porta 0 | Conferir `ov02c10-uf-0` no `libcamhal_profile.xml` (patch 1) |
| Imagem esverdeada/lavada | Tuning errado | Patch 2 (`1SG204N3`); no SoftISP, o tuning é outro arquivo (`ov02c10.yaml` do libcamera) |
| Firefox lista 30+ câmeras "ipu6" que falham | Ele varre os nós V4L2 crus | `media.webrtc.camera.allow-pipewire = true` |
| Chrome: "dispositivo não encontrado" | Sem câmera PipeWire por padrão | `--enable-features=WebRtcPipeWireCamera` |
| `/dev/video50` some após restart do relay | Número não fixo ou módulo sem `exclusive_caps` | Fixar `video_nr=50` (o módulo NixOS já faz via `hardware.ipu6.videoDeviceNumber`) |
| Stream falha com erro de permissão no PSYS | ACL `uaccess` não aplicada / usuário fora do grupo `video` | `getfacl /dev/intel-ipu6-psys*`; reiniciar a sessão |
| Não probe a câmera com `cam` enquanto um app transmite | O libcamera reinicializa o sensor e desfaz os flips | Feche o app antes de diagnosticar |

Som não entra aqui: neste modelo ele funciona pelo SOF sem fix
(ver [hardware.md](hardware.md)). O `fix` de `hda-verb` que circula
para o Book3 Ultra é do caminho HDA legado e **não** deve ser usado
com o SOF ativo.
