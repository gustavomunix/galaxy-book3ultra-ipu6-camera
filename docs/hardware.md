# Fatos de hardware — NP960XFH (Galaxy Book3 Ultra)

Conferidos nesta máquina e nos drivers Windows exportados pelo dono
(`INVENTORY.md`/`FINDINGS.md` do projeto de exportação de drivers).

| Peça | Fato | Consequência no Linux |
|---|---|---|
| Sensor | OmniVision **OV02C10**, montado **de cabeça para baixo**; a BIOS/SSDB reporta rotação 0° | Precisa flip H+V (sensor) ou rotação 180° no driver/libcamera |
| Clock do sensor | A placa alimenta **26 MHz**; o driver in-tree só aceita 19,2 MHz e recusa o probe (`external clock 26000000 is not supported`) | Driver fora da árvore do Andycodeman (26 MHz + parâmetros de ganho/PLL) |
| Porta CSI-2 | Sensor na **porta 0** (`ov02c10-uf-0`) | O `libcamhal_profile.xml` da Intel só lista `-uf-1/-uf-2` → patch 0001 |
| Tuning AIQ | Intel publica `OV02C10_1BG203N3_ADL` e `OV02C10_1SG204N3_ADL`; neste módulo o **1SG204N3** ficou melhor | Patch 0002 no primeiro `<Sensor>` |
| ISP | Intel **IPU6 `ipu6ep`** (Raptor Lake, PCI `8086:a75d` 00:05.0) + **IVSC** (`mei-vsc`, `ivsc-ace`, `ivsc-csi` no initrd) | Driver PSYS fora da árvore (intel/ipu6-drivers); firmware IVSC |
| Áudio (contexto) | Codec Realtek **ALC298** (subsistema `144dc1cc`), amps MAX98390 no Windows | No Linux sai pelo **SOF** (`sof-hda-dsp`) sem fix nenhum neste modelo — não confundir com o speaker-fix do Book4/5 |
| Leitor de digital | Egis `1c7a:05a1` (ETU905A80-E) | Fora do escopo deste repo; ver README do aphesist para SDCP |

O clock de 26 MHz é propriedade **da placa, não do modelo**: duas
unidades NP960XFH podem divergir. Decida pelo `dmesg`, nunca pelo
nome do modelo.
