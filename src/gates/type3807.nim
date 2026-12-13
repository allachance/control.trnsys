## TRNSYS Type3807: NOT logic gate, 1 when its single input is false.

{.used.} # Only adds TYPE3807 to the DLL exports; nothing imports a symbol from it.

import ../bindings/trnsys

proc TYPE3807() {.cdecl, exportc: "TYPE3807", dynlib.} =
  ## NOT: 1 when its single input is false.
  # ------------------------------------------------------------
  # VERSION
  # ------------------------------------------------------------
  if getIsVersionSigningTime() != 0:
    setTypeVersion(17)
    return

  # ------------------------------------------------------------
  # END OF TIMESTEP / END OF SIMULATION
  # ------------------------------------------------------------
  if getIsLastCallOfSimulation() != 0 or getIsEndOfTimestep() != 0:
    return

  # ------------------------------------------------------------
  # INITIALIZATION
  # ------------------------------------------------------------
  if getIsFirstCallOfSimulation() != 0:
    setNumberOfParameters(1)
    setNumberOfInputs(1)
    setNumberOfDerivatives(0)
    setNumberOfOutputs(1)
    setIterationMode(1)
    setNumberStoredVariables(0, 0)
    setNumberOfDiscreteControls(0)
    return

  # ------------------------------------------------------------
  # START OF SIMULATION
  # ------------------------------------------------------------
  if getIsStartTime() != 0:
    if int(getParameterValue(1)) notin 1..3:
      foundBadParameter(1, "Fatal", "Mode must be 1, 2 or 3")

    setOutputValue(1, 0.0)
    return

  # ------------------------------------------------------------
  # RE-READ PARAMETERS
  # ------------------------------------------------------------
  if getIsReReadParameters() != 0:
    discard

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  # Parameters are read on every call because a deck may hold several units of this gate.
  let
    mode = int(getParameterValue(1))
    value = getInputValue(1)

  # Mode 1 only accepts exactly 0 or 1.
  if mode == 1 and value != 0.0 and value != 1.0:
    foundBadInput(1, "Fatal", "Input must be 0 or 1 in mode 1")
    return

  let isTrue =
    case mode
    of 1: value == 1.0 # Binary
    of 2: value > 0.0 # Positive
    else: value != 0.0 # Nonzero

  # NOT inverts its single input.
  let output = if isTrue: 0.0 else: 1.0
  setOutputValue(1, output)
