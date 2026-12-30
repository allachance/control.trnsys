## Proforma of Type3804, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "NOR Logic Gate",
  typeNumber = 3804,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "May 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3804 is a logical NOR: it returns 0 if at least one input is true, else 1.")

proforma.add("parameter", "Mode", valueType = "integer", min = 1, max = 3, default = 1,
  definition =
    "(1): Inputs must be exactly 0 or 1; other values stop the simulation with an error.\n" &
    "(2): Inputs are true if greater than 0.\n" &
    "(3): Inputs are true if not 0.")
proforma.add("input", "Input", valueType = "real", default = 0, definition = "Input to evaluate, true or false as Mode says.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(2), max = some(100))
proforma.add("output", "Output", valueType = "integer", min = 0, max = 1, definition = "0 if at least one input is true, else 1.")
