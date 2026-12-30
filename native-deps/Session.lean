-- Isolated trusted host tool. This is an emitter, not a proof of lowering.
def literal (name value : String) : String :=
  "@" ++ name ++ " = private constant [" ++ toString (value.length + 1) ++
  " x i8] c\"" ++ value ++ "\\00\""

def emit (digest plan : String) : String :=
  String.intercalate "\n" [
    literal "pkg" "archive_store", literal "sym" "session_blocking",
    literal "hash" digest, literal "plan" plan,
    "declare i32 @atto_native_launch_session(i32, ptr, ptr, ptr, ptr, ptr)",
    "define i32 @main(i32 %argc, ptr %argv) {",
    "  %rc = call i32 @atto_native_launch_session(i32 %argc, ptr %argv, ptr @pkg, ptr @sym, ptr @hash, ptr @plan)",
    "  ret i32 %rc", "}"]

def main (args : List String) : IO UInt32 := do
  let ["--native-session-v1", "regular", "archive_store", "session_blocking", digest, _] := args
    | return 1
  if digest.length != 64 || !digest.toList.all (fun c => "0123456789abcdef".toList.contains c) then
    return 1
  let some checker ← IO.getEnv "ATTO_SESSION_CHECKER" | return 1
  if !checker.startsWith "/" then return 1
  let out ← IO.Process.output { cmd := checker, args := args.toArray }
  if out.exitCode != 0 || !out.stderr.isEmpty || !out.stdout.endsWith "\n" then return 1
  let plan := (out.stdout.dropEnd 1).toString
  if plan.length < 6 || plan.length > 195 || plan.length % 3 != 0 ||
     !plan.toList.all (fun c => "apcsvr0123456789".toList.contains c) then return 1
  IO.println (emit digest plan)
  return 0
