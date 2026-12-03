# Instalação — Arch Linux

O caminho testado no Arch é o do autor dos fixes, mantido por ele:

1. Driver do sensor + rotação/ganho:
   [aphesist/galaxy-book3-ultra-linux](https://github.com/aphesist/galaxy-book3-ultra-linux)
   (pasta `camera/`), sobre o driver do
   [Andycodeman](https://github.com/Andycodeman/samsung-galaxy-book-linux-fixes).
2. Pipeline Intel completo (PKGBUILDs de `ipu6-psys-dkms`,
   `intel-ipu6-camera-bin`, `intel-ipu6-camera-hal`,
   `libcamera-ipu6`):
   [aphesist/galaxy-book3-ultra-ipu6-camera](https://github.com/aphesist/galaxy-book3-ultra-ipu6-camera).

A diferença deste repo no Arch: lá o pipeline entra pelo **handler
IPU6 do libcamera** (fork do kervel), expondo a câmera como nó
libcamera no PipeWire; aqui documentamos o mesmo HAL também pelo
relay V4L2 (caminho do NixOS). Os três fixes de configuração são
idênticos e estão em [patches/](../patches) em formato portátil —
se preferir montar o HAL à mão a partir do fonte da Intel, aplique-os
com `patch -p1` (ver [install-generic.md](install-generic.md)).

Nada aqui substitui os PKGBUILDs dele; este repo os referencia e
credita (ver [attributions.md](attributions.md)).
