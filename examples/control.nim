## Writes `control.dck`, the example deck, with TRNCode, then runs it in TRNSYS with TRNRun: `nimble example`.
##
## Run it after `nimble deploy`, and commit the deck: both use the Types installed in TRNSYS.
## The results are in `control.out`, beside the deck.

import std/[os, strutils]

import trnrun

import ../vendor/trncode

let deck = newDeck("control example: cooling only while the room is occupied")
deck.addControlCards()
deck["START"] = 0
deck["STOP"] = 48
deck["STEP"] = 0.25

# A daily temperature wave between 18 and 26, and a room occupied from 8:00 to 18:00.
deck.addEquations("Room", {
  "Temperature": "22 + 4 * SIN(15 * (TIME - 9))",
  "TooHot": "GT(Temperature, 24)",
  "Occupied": "GE(MOD(TIME, 24), 8) * LT(MOD(TIME, 24), 18)"})

let andGate = deck.addComponent("Type3801", name = "And")
andGate.parameters["Mode"] = 1
andGate.inputs[0].value = "TooHot"
andGate.inputs[1].value = "Occupied"

let printer = deck.addComponent("Type25c", name = "Printer")
printer.externalFiles[0] = "***.out"
deck.resize(printer, "Input to be printed", 4)
printer.inputs[0].value = "Temperature"
printer.inputs[1].value = "Occupied"
printer.inputs[2].value = "TooHot"
printer.inputs[3] = andGate.outputs["Output"]
for i, column in ["Temperature", "Occupied", "TooHot", "CoolingOn"]:
  printer.inputs[i].initialValue = column

let problems = deck.check()
if problems.len > 0:
  quit("control.dck: " & problems.join("\n"))

let deckFile = deck.toDck(currentSourcePath().parentDir / "control.dck")
echo "wrote ", deckFile

let manager = newSimulationManager(workers = 1, stopOnError = true)
discard manager.add(deckFile)
manager.wait()
manager.close()
