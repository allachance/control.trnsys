## Runs decks in TRNSYS, which loads the installed Type3801-3807: run `nimble deploy` first.
## `nimble test` writes the valid decks before each run, with `write_deck.nim`: git ignores them.
## The trnrun library downloads its own executables on first use.

import std/[os, sequtils, strformat, strutils, tables, times, unittest]

import trnrun

const
  TrnExe = "C:/TRNSYS18/Exe/TrnEXE64.exe"
  InstalledDll = "C:/TRNSYS18/UserLib/ReleaseDLLs/control.dll"
  TestsDir = currentSourcePath().parentDir
  BuiltDll = TestsDir.parentDir / "build/dll/ReleaseDLLs/control.dll"
  DeckDir = TestsDir / "dck"
  RunsDir = TestsDir.parentDir / "build" / "tests" ## For the bad decks.

  # The number of true inputs at each time, from TIME 1.
  Four = @[1, 1, 2, 1, 2, 2, 3, 1, 2, 2, 3, 2, 3, 3, 4, 0] ## Bits set in the time, on four bits.
  Two = @[1, 1, 2, 0, 1, 1, 2, 0, 1, 1, 2, 0, 1, 1, 2, 0]
  # The inputs of the `_modes` decks at TIME 1 to 9 are:
  # (-1, 0), (-1, 0.5), (0, -0.5), (0, 0), (0, 0.5), (1, -0.5), (1, 0), (1, 0.5) and (-1, -0.5).
  Positive = @[0, 1, 0, 0, 1, 1, 1, 2, 0]
  Nonzero = @[1, 2, 1, 0, 1, 2, 1, 2, 2]

func outputs(trueCounts: seq[int], ones: set[0..4]): seq[int] =
  ## 1 where the number of true inputs is one of `ones`.
  trueCounts.mapIt(int(it in ones))

func gate(two, four: set[0..4]): seq[(string, seq[(string, seq[int])])] =
  ## The columns of a gate's two decks, from the numbers of true inputs, of two or four, that give 1.
  @{
    "": @{"Four": Four.outputs(four), "Two": Two.outputs(two)},
    "_modes": @{"Positive": Positive.outputs(two), "Nonzero": Nonzero.outputs(two)}}

# The outputs of each deck at each time from 1, by column.
var expected = @{
  "not": @{
    "Binary": @[0, 1, 0, 1, 0, 1, 0, 1, 0],
    # The input is 0, 0.5, -0.5, 0...
    "Positive": @[1, 0, 1, 1, 0, 1, 1, 0, 1],
    "Nonzero": @[1, 0, 0, 1, 0, 0, 1, 0, 0]},
}
for (name, decks) in {
  "and": gate({2}, {4}),
  "nand": gate({0, 1}, {0..3}),
  "or": gate({1, 2}, {1..4}),
  "nor": gate({0}, {0}),
  "xor": gate({1}, {1, 3}),
  "xnor": gate({0, 2}, {0, 2, 4}),
}:
  for (suffix, columns) in decks:
    expected.add (name & suffix, columns)

proc run(deckFile: string): Simulation =
  ## Runs a deck to its end; its outcome and fatals are shown if the calling test fails.
  let daemon = newDaemon(workers = 1)
  defer: daemon.close()
  let settings = SimulationSettings(
    trnexePath: some(TrnExe),
    watchTimeout: some(120_000),
    killOnTimeout: some(true))
  result = daemon.wait(daemon.add(deckFile, settings))

  checkpoint &"{deckFile}: {result.trnrunStatus} {result.trnrunMessage} {result.error}"
  for line in result.diagnostics:
    checkpoint line
  for log in result.logs:
    if log.severity == sevFatal:
      checkpoint &"Fatal from unit {log.unitId}, type {log.typeId}: {log.message} {log.information}"

proc writeDeck(name: string, typeNumber: int, parameters: seq[float], inputs: seq[float]): string =
  ## Writes a deck with one Type, as unit 2, whose inputs are the constants `inputs`, and returns its path.
  createDir RunsDir
  result = RunsDir / name & ".dck"
  var equations = &"EQUATIONS {inputs.len}\n"
  for i, formula in inputs:
    equations.add &"IN{i + 1} = {formula}\n"
  var cards = ""
  if parameters.len > 0:
    cards.add &"PARAMETERS {parameters.len}\n" & parameters.join(" ") & "\n"
  cards.add &"INPUTS {inputs.len}\n"
  for i in 1 .. inputs.len:
    cards.add &"IN{i} "
  cards.add "\n" & repeat("0 ", inputs.len) & "\n"
  writeFile result, &"""
VERSION 18
SIMULATION 0 4 1
{equations}UNIT 2 TYPE {typeNumber} Bad
{cards}END
"""

proc readPrinter(path: string): Table[float, Table[string, float]] =
  ## Reads a Type25 output file: the values by time, then by column name.
  result = initTable[float, Table[string, float]]()
  var names: seq[string] = @[]
  for line in lines(path):
    let cells = line.splitWhitespace()
    if names.len == 0:
      names = cells
    elif cells.len > 0:
      var row = initTable[string, float]()
      for i, cell in cells:
        row[names[i]] = parseFloat(cell)
      result[row["TIME"]] = row

suite "TRNSYS decks":
  test "the installed Types are up to date":
    checkpoint "Run `nimble deploy`: the other tests would run old Types"
    require fileExists(BuiltDll) and fileExists(InstalledDll)
    for source in walkDirRec(TestsDir.parentDir / "src").toSeq() & TestsDir.parentDir / "vendor/trnsys.nim":
      if not source.extractFilename().startsWith("proforma"): # Not in the DLL.
        checkpoint source
        check getLastModificationTime(source) <= getLastModificationTime(BuiltDll)
    check sameFileContent(BuiltDll, InstalledDll)

  for (name, columns) in expected:
    test name & " runs without errors and prints the expected value of every output":
      let sim = run(DeckDir / name & ".dck")
      require sim.succeeded == some(true)
      check sim.fatals == 0
      let printed = readPrinter(DeckDir / name & ".out")
      check printed[1.0].len == columns.len + 1 # And TIME.
      for (column, values) in columns:
        for i, value in values:
          let time = float(i + 1)
          checkpoint &"{column} at {time}: {printed[time][column]}, expected {value}"
          check printed[time][column] == float(value)

  test "outputs at the start time are 0":
    check run(DeckDir / "nand.dck").succeeded == some(true)
    check readPrinter(DeckDir / "nand.out")[0.0]["Two"] == 0.0

template checkRefused(name: string, typeNumber: int, parameters: seq[float], inputs: seq[float], problem: string) =
  ## The Type must report `problem`.
  ## A template, because a `check` failing inside a proc does not mark the test as failed.
  let sim = run(writeDeck(name, typeNumber, parameters, inputs))
  check sim.succeeded == some(false)
  let fatals = sim.logs.filterIt(it.severity == sevFatal and it.typeId == some(typeNumber))
  check fatals.len > 0
  for log in fatals:
    check log.unitId == some(2)
    check problem in log.information.get("")

suite "Bad values":
  for typeNumber in 3801..3807:
    let good = if typeNumber == 3807: @[1.0] else: @[1.0, 1]
    test &"Type{typeNumber} stops the simulation on an unknown mode":
      checkRefused(&"mode_{typeNumber}", typeNumber, @[4.0], good, "Mode must be 1, 2 or 3")
    test &"Type{typeNumber} stops the simulation on an input that is not 0 or 1 in Mode 1":
      checkRefused(&"input_{typeNumber}", typeNumber, @[1.0], good[0 ..< ^1] & 0.5, "Input must be 0 or 1 in mode 1")
