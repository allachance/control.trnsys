## Writes the proformas of Type3801-3807 for TRNSYS 18 with TRNCode; `nimble dist` runs it with the folder
## to write in.
##
## Each Type has its proforma beside it, in its group folder. It is written in the subfolder of its Studio category,
## with its icon from `assets`, where Studio looks.

import std/[os, strformat]

import ../vendor/trncode
import gates/[proforma3801, proforma3802, proforma3803, proforma3804, proforma3805, proforma3806, proforma3807]

const Assets = currentSourcePath().parentDir.parentDir / "assets"

proc write(category: string, proformas: openArray[(int, Proforma)]) =
  let dir = paramStr(1) / "Control (Addons)" / category
  createDir dir
  for (typeNumber, proforma) in proformas:
    copyFileToDir(Assets / &"Type{typeNumber}.bmp", dir)
    echo "wrote ", proforma.toXmltmf(dir / &"Type{typeNumber}.xmltmf")

write("Logic Gates", {
  3801: proforma3801.proforma,
  3802: proforma3802.proforma,
  3803: proforma3803.proforma,
  3804: proforma3804.proforma,
  3805: proforma3805.proforma,
  3806: proforma3806.proforma,
  3807: proforma3807.proforma,
})
