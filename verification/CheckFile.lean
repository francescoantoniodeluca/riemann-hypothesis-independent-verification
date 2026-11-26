import Main

open Comparator in
def compareFiles (dir : System.FilePath) : Comparator.M Unit := do
  let loadFile (name : String) := do
    let handle ← IO.FS.Handle.mk (dir / name) .read
    Export.parseStream (IO.FS.Stream.ofHandle handle)
  let challenge ← loadFile "challenge.ndjson"
  let solution ← loadFile "solution.ndjson"
  let names ← getTheoremNames
  let legal ← getLegalAxioms
  IO.ofExcept <| Comparator.compareAt challenge solution (names ++ legal)
    (← getDefinitionNames) (← primitiveTargets)
  IO.ofExcept <| Comparator.checkAxioms solution names (← getDefinitionNames) legal
  IO.println "Statements and allowed axioms match."
  if let some err ← runKernel solution then throw (IO.userError err)

#eval show IO Unit from do
  let some dir ← IO.getEnv "AUDIT_EXPORT_DIR" | throw (IO.userError "missing directory")
  let json ← IO.ofExcept <| Lean.Json.parse (← IO.FS.readFile (System.FilePath.mk dir / "comparator.json"))
  let config ← IO.ofExcept <| Lean.fromJson? (α := Comparator.Config) json
  Comparator.M.run (compareFiles dir) config
