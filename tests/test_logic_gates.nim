## Runs each gate's deck in TRNSYS, which loads the installed Type3801-3807: run `nimble deploy` first.
## Needs trnrun on PATH (`py -m pip install trnrun`, then add its trnrun\bin folder to PATH).
## One deck per gate keeps each under the TRNSYS Demo limit of five components.

import std/[os, osproc, unittest]

const
  TrnExe = "C:/TRNSYS18/Exe/TrnEXE64.exe"
  DeckDir = currentSourcePath().parentDir() / "dck"

suite "TRNSYS decks":
  for gate in ["and", "nand", "or", "nor", "xor", "xnor", "not"]:
    test gate & " runs without errors":
      let trnrun = findExe("trnrun")
      if trnrun.len == 0:
        checkpoint "trnrun not found on PATH: run `py -m pip install trnrun`, then add its trnrun\\bin folder to PATH"
      require trnrun.len > 0
      # trnrun exits non-zero on fatal errors in the .log, which TrnEXE's own exit code does not report.
      check execCmd(quoteShellCommand([trnrun, DeckDir / gate & ".dck", "--trnexePath:" & TrnExe,
        "--watchTimeout:120000", "--killOnTimeout:true", "--severity:Fatal"])) == 0
