extends SceneTree
## Shared headless test harness.
## - check() records a failure instead of assert(), so one failure never stops the run;
## - a watchdog ends the process if a script error aborts the test before finish(),
##   so TESTS_WINDOWS.bat can never hang.
const TIMEOUT_SECONDS := 600.0
var passed: int = 0
var failed: int = 0
var finished: bool = false

func _initialize() -> void:
	create_timer(TIMEOUT_SECONDS).timeout.connect(_on_timeout)
	call_deferred("run_test")

# Override in each test.
func run_test() -> void:
	finish()

func check(condition: bool, name: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		printerr("FAIL ",name)

func finish(label: String = "") -> void:
	if finished: return
	finished = true
	var title: String = label if not label.is_empty() else get_script().resource_path.get_file()
	print("RESULT %s: %d PASS / %d FAIL" % [title,passed,failed])
	quit(0 if failed == 0 else 1)

func _on_timeout() -> void:
	if finished: return
	finished = true
	printerr("FAIL timeout or script error: the test did not reach finish() (see SCRIPT ERROR above)")
	quit(2)
