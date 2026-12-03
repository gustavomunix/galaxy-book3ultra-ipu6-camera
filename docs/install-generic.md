# Instalação — genérica (qualquer distro)

Roteiro manual a partir dos upstreams. Não testado fora de
NixOS/Arch pelos autores deste repo — os passos são os mesmos que os
pacotes automatizam. Kernel ≥ 6.10.

## 1. Driver do sensor (26 MHz + rotação)

Use o DKMS do [Andycodeman/samsung-galaxy-book-linux-fixes](https://github.com/Andycodeman/samsung-galaxy-book-linux-fixes)
(`webcam-fix-libcamera` / `ov02c10-26mhz-fix`), que já traz o quirk
de rotação do 960XFH. Confirme no `dmesg` que o probe passou.

## 2. Driver PSYS (kernel)

```sh
git clone https://github.com/intel/ipu6-drivers
# DKMS: o repo traz dkms.conf; ou compile com o Makefile dele
sudo dkms add . && sudo dkms install ipu6/1.0  # ajuste à versão do repo
lsmod | grep intel_ipu6_psys
```

Firmware do IPU6/IVSC vem do `linux-firmware` da distro.

## 3. Bibliotecas AIQ (binárias, Intel)

```sh
git clone https://github.com/intel/ipu6-camera-bins
# instale lib/*.so (perfil ipu6ep) e include/ nos paths que o HAL espera
```

Licença proprietária da Intel — redistribuição nos termos do repo.

## 4. HAL (libcamhal) com os fixes deste notebook

```sh
git clone https://github.com/intel/ipu6-camera-hal
cd ipu6-camera-hal
patch -p1 < /caminho/deste-repo/patches/0001-libcamhal-profile-ov02c10-csi-port-0.patch
patch -p1 < /caminho/deste-repo/patches/0002-ov02c10-tuning-1sg204n3.patch
python3 /caminho/deste-repo/patches/ov02c10-flip.py config/linux/ipu6ep/sensors/ov02c10-uf.xml
cmake -B build -DCMAKE_INSTALL_PREFIX=/usr -DIPU_VERSIONS=ipu6ep \
  -DBUILD_CAMHAL_ADAPTOR=ON -DBUILD_CAMHAL_PLUGIN=ON -DUSE_PG_LITE_PIPE=ON
cmake --build build && sudo cmake --install build
```

## 5. Plugin GStreamer + relay

Compile o [intel/icamerasrc](https://github.com/intel/icamerasrc)
(autotools) contra o HAL. Depois exponha a câmera num V4L2 fixo:

```sh
sudo modprobe v4l2loopback video_nr=50 card_label="Built-in Front Camera" exclusive_caps=1
gst-launch-1.0 icamerasrc ! "video/x-raw,format=NV12,width=1920,height=1080" \
  ! videoconvert ! v4l2sink device=/dev/video50
```

Em produção, rode o `gst-launch` como serviço (systemd) com restart
automático — é o que o `v4l2-relayd` do NixOS faz. Garanta acesso a
`/dev/intel-ipu6-psys*` (grupo `video` + `uaccess`) para o usuário da
sessão.

## 6. Navegadores

Firefox: `media.webrtc.camera.allow-pipewire = true`.
Chromium/Chrome: `--enable-features=WebRtcPipeWireCamera` (some na
linha `--enable-features` existente, se houver).
