## Writes the decks in `tests/dck`, which `test_deck.nim` runs, with TRNCode: `nimble test` runs it first.
##
## Git ignores the decks. Run `nimble deploy` first: TRNCode reads the proformas installed in TRNSYS Studio.
## Its name does not start with `t`, or `nimble test` would run it as a test.
## Each deck keeps to the five components of the TRNSYS Demo, with its printer.

import std/[os, strformat, strutils]

import ../vendor/trncode

type
  Equation = (string, string) ## A name and its formula.
  Unit = tuple[proforma, name: string, parameters: seq[int], inputs: seq[string]]
    ## A component to test; its inputs are names of equations.

const
  DeckDir = currentSourcePath().parentDir / "dck"
  Binary = @[("IN1", "MOD(INT(TIME / 8), 2)"), ("IN2", "MOD(INT(TIME / 4), 2)"), ("IN3", "MOD(INT(TIME / 2), 2)"),
    ("IN4", "MOD(TIME, 2)")] ## The 16 combinations of four inputs, from TIME 1 to 16.
  Signed = @[("IN1", "MOD(INT(TIME / 3), 3) - 1"), ("IN2", "(MOD(TIME, 3) - 1) / 2")]
    ## The 9 combinations of -1, 0 and 1 with -0.5, 0 and 0.5, from TIME 1 to 9.

proc len(values: Values): int =
  result = 0
  for _ in values:
    inc result

proc writeDeck(name: string, stop: int, equations: seq[Equation], units: seq[Unit]) =
  ## Writes a deck that prints the output of each of `units`, in a column of its name, which `test_deck.nim` reads.
  let deck = newDeck(&"Type3801-3807 test: {name}")
  deck.addControlCards()
  deck["START"] = 0
  deck["STOP"] = stop
  deck["STEP"] = 1
  deck.addEquations("Inputs", equations)

  let printer = deck.addComponent("Type25c", name = "Printer")
  printer.externalFiles[0] = "***.out"
  if units.len > 1:
    deck.resize(printer, "Input to be printed", units.len)
  for column, unit in units:
    let component = deck.addComponent(unit.proforma, name = unit.name)
    for i, parameter in unit.parameters:
      component.parameters[i] = parameter
    if component.inputs.len != unit.inputs.len:
      deck.resize(component, "Input", unit.inputs.len)
    for i, input in unit.inputs:
      component.inputs[i].value = input
    printer.inputs[column] = component.outputs[0]
    printer.inputs[column].initialValue = unit.name

  let problems = deck.check()
  if problems.len > 0:
    quit(name & ".dck: " & problems.join("\n"))
  echo "wrote ", deck.toDck(DeckDir / name & ".dck")

createDir DeckDir

for (name, proforma) in [("AND", "Type3801"), ("NAND", "Type3802"), ("OR", "Type3803"), ("NOR", "Type3804"),
    ("XOR", "Type3805"), ("XNOR", "Type3806")]:
  let deckName = name.toLowerAscii()
  writeDeck(deckName, 16, Binary, @[
    (proforma, "Four", @[1], @["IN1", "IN2", "IN3", "IN4"]),
    (proforma, "Two", @[1], @["IN3", "IN4"])])
  writeDeck(deckName & "_modes", 9, Signed, @[
    (proforma, "Positive", @[2], @["IN1", "IN2"]),
    (proforma, "Nonzero", @[3], @["IN1", "IN2"])])

writeDeck("not", 9, Signed & @[("BIT", "MOD(TIME, 2)")], @[
  ("Type3807", "Binary", @[1], @["BIT"]),
  ("Type3807", "Positive", @[2], @["IN2"]),
  ("Type3807", "Nonzero", @[3], @["IN2"])])
