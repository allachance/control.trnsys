# control.trnsys

TRNSYS logic gate components (Type3801–3807) for control logic.

The TRNSYS calculator and equations already have `AND`, `OR` and `NOT`, which are usually faster to simulate. These components do the same without writing formulas, and add the other gates.

- [Logic Gates](#logic-gates)
  - [Type3801: AND Logic Gate](#type3801-and-logic-gate)
  - [Type3802: NAND Logic Gate](#type3802-nand-logic-gate)
  - [Type3803: OR Logic Gate](#type3803-or-logic-gate)
  - [Type3804: NOR Logic Gate](#type3804-nor-logic-gate)
  - [Type3805: XOR Logic Gate](#type3805-xor-logic-gate)
  - [Type3806: XNOR Logic Gate](#type3806-xnor-logic-gate)
  - [Type3807: NOT Logic Gate](#type3807-not-logic-gate)

## Requirements

- TRNSYS 18 (64-bit)

## Installation

### With trn

Install with [trn](https://github.com/allachance/trn):

```powershell
trn install https://github.com/allachance/control.trnsys
```

It installs as `control`. To update it later:

```powershell
trn update control
```

This package replaces `logic-gates`, which has the same Type3801–3807. If you have it, uninstall it first:

```powershell
trn uninstall logic-gates
```

### Manually

1. Download the `.trnpkg` file from
   [GitHub Releases](https://github.com/allachance/control.trnsys/releases).
2. Change its extension to `.zip` and extract it.
3. Copy the `Studio` and `UserLib` folders into your TRNSYS directory.

### After installing

Restart TRNSYS Studio, then find the components under:

**Control (Addons)**.

## Usage

Add a component, set its number of inputs if it asks for one, and connect them.
See the [example deck](examples/control.dck), which turns cooling on above 24 degrees, only while the room is occupied.

### Mode

Every component has a `Mode` parameter, which sets how its inputs are read:

- `1`: `1` is true and `0` is false. Any other value stops the simulation with an error
- `2`: true if greater than `0`
- `3`: true if not `0`

## Logic Gates

Combine all their inputs into one output. With two inputs:

| Input-1 | Input-2 | AND | NAND | OR  | NOR | XOR | XNOR |
| ------- | ------- | --- | ---- | --- | --- | --- | ---- |
| 0       | 0       | 0   | 1    | 0   | 1   | 0   | 1    |
| 0       | 1       | 0   | 1    | 1   | 0   | 1   | 0    |
| 1       | 0       | 0   | 1    | 1   | 0   | 1   | 0    |
| 1       | 1       | 1   | 0    | 1   | 0   | 0   | 1    |

At the start time, the output of every gate is `0`: the calculations start with the first timestep.

### Type3801: AND Logic Gate

Checks if all the inputs are true.

**Parameters**

1. `Mode` (integer, default `1`)\
   How inputs are read: see [Mode](#mode)

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Inputs to evaluate, `2` to `100` inputs

**Outputs**

1. `Output` (integer)\
   `1` if all inputs are true, else `0`

### Type3802: NAND Logic Gate

Checks if at least one input is false.

**Parameters**

1. `Mode` (integer, default `1`)\
   How inputs are read: see [Mode](#mode)

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Inputs to evaluate, `2` to `100` inputs

**Outputs**

1. `Output` (integer)\
   `0` if all inputs are true, else `1`

### Type3803: OR Logic Gate

Checks if at least one input is true.

**Parameters**

1. `Mode` (integer, default `1`)\
   How inputs are read: see [Mode](#mode)

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Inputs to evaluate, `2` to `100` inputs

**Outputs**

1. `Output` (integer)\
   `1` if at least one input is true, else `0`

### Type3804: NOR Logic Gate

Checks if all the inputs are false.

**Parameters**

1. `Mode` (integer, default `1`)\
   How inputs are read: see [Mode](#mode)

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Inputs to evaluate, `2` to `100` inputs

**Outputs**

1. `Output` (integer)\
   `0` if at least one input is true, else `1`

### Type3805: XOR Logic Gate

Checks if an odd number of inputs are true.

**Parameters**

1. `Mode` (integer, default `1`)\
   How inputs are read: see [Mode](#mode)

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Inputs to evaluate, `2` to `100` inputs

**Outputs**

1. `Output` (integer)\
   `1` if an odd number of inputs are true, else `0`

### Type3806: XNOR Logic Gate

Checks if an even number of inputs are true.

**Parameters**

1. `Mode` (integer, default `1`)\
   How inputs are read: see [Mode](#mode)

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Inputs to evaluate, `2` to `100` inputs

**Outputs**

1. `Output` (integer)\
   `1` if an even number of inputs are true, else `0`

### Type3807: NOT Logic Gate

Inverts its input.

**Parameters**

1. `Mode` (integer, default `1`)\
   How inputs are read: see [Mode](#mode)

**Inputs**

1. `Input` (real)\
   Input to invert

**Outputs**

1. `Output` (integer)\
   `1` if the input is false, else `0`

## License

control.trnsys is available under the [MIT License](LICENSE).
