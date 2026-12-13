import std/strutils

# Package
version = "0.2.0"
author = "Alex Lachance"
description = "AND, NAND, OR, NOR, XOR, XNOR and NOT logic gates for TRNSYS"
license = "MIT"
srcDir = "src"

# Dependencies
requires "nim >= 2.2.12"

# Config
type
  Mode = object
    name: string
    flags: seq[string]
    dirPrefix: string

  Arch = object
    name: string ## trn.toml table: x64 is TRNSYS 18 64-bit.
    cpu: string
    target: string
    trnLib: string

const
  mainFile = "logicgates.nim"
  dllFile = "type3801-3807.dll"
  typeNumbers = 3801 .. 3807
  dllDir = "build/dll"
  cacheDir = "build/nimcache"
  distDir = "dist"
  proformaDir = "build/proformas"
  studioCategory = "Utility (Addons)/Logic Gates"
  zigcc = "scripts/zigcc.bat"

  releaseMode = Mode(name: "release", flags: @["-d:release", "--opt:speed"], dirPrefix: "ReleaseDLLs")
  debugMode = Mode(name: "debug", flags: @["-d:debug", "--linedir:on"], dirPrefix: "DebugDLLs")

  x64 = Arch(name: "x64", cpu: "amd64", target: "x86_64-windows-gnu", trnLib: "C:/TRNSYS18/Exe/TRNDll64.lib")

# Build
proc compileDll(mode: Mode, arch: Arch) =
  let dir = dllDir & "/" & arch.name & "/" & mode.dirPrefix

  if not fileExists(zigcc):
    quit("Missing zig cc wrapper: " & zigcc)
  if not fileExists(arch.trnLib):
    quit("Missing TRNSYS import library: " & arch.trnLib)

  mkDir dir

  var args: seq[string]
  args.add "nim c"
  args.add "--app:lib"
  args.add "--os:windows"
  args.add "--cpu:" & arch.cpu
  args.add "--cc:clang"
  args.add "--clang.exe:" & zigcc
  args.add "--clang.linkerexe:" & zigcc
  args.add "--passC:--target=" & arch.target
  args.add "--passL:--target=" & arch.target
  args.add "--passL:" & arch.trnLib
  args.add "--nimcache:" & cacheDir & "/" & arch.name & "/" & mode.name
  args.add "--out:" & dir & "/" & dllFile
  args.add mode.flags
  args.add srcDir & "/" & mainFile

  exec args.join(" ")

proc compileAllDlls() =
  if dirExists(dllDir):
    rmDir dllDir

  compileDll(releaseMode, x64)
  compileDll(debugMode, x64)

proc buildPackage() =
  if "version = \"" & version & "\"" notin readFile("trn.toml"):
    quit("trn.toml version must match logicgates.nimble: " & version)
  if dirExists(distDir):
    rmDir distDir
  if dirExists(proformaDir):
    rmDir proformaDir

  let dir = proformaDir & "/" & x64.name & "/" & studioCategory
  mkDir dir
  for number in typeNumbers:
    for ext in [".bmp", ".tmf"]:
      cpFile "proformas/Type" & $number & ext, dir & "/Type" & $number & ext

  exec "trn build"

# Tasks
task bin, "Build all DLLs":
  compileAllDlls()

task dist, "Build all DLLs and the trn package":
  compileAllDlls()
  buildPackage()

task deploy, "Build the trn package and install it":
  compileAllDlls()
  buildPackage()
  exec "trn install " & distDir & "/logic_gates-" & version & "-x64.trnpkg"

task release64, "Build the 64-bit release DLL":
  compileDll(releaseMode, x64)

task debug64, "Build the 64-bit debug DLL":
  compileDll(debugMode, x64)
