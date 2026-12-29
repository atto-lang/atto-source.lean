import AttoLean

/-- attoc-lean: fail-closed scaffold. Prints its version; refuses every compilation request. -/
def main (args : List String) : IO UInt32 := do
  match args with
  | ["--version"] =>
    IO.println "attoc-lean 0.0.0-scaffold"
    return 0
  | _ =>
    IO.eprintln "ATTO-E-CAPABILITY-UNSUPPORTED: attoc-lean is a scaffold; no Atto frontend or backend is implemented yet"
    return 2
