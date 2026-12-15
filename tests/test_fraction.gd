# tests/test_fraction.gd — Frac 순수 함수 헤드리스 테스트 (SceneTree 스크립트)
extends SceneTree

var passed := 0
var failed := 0

func check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + msg)

func _init() -> void:
	check(Frac.eq(1, 2, 2, 4), "1/2 == 2/4")
	check(Frac.eq(3, 4, 9, 12), "3/4 == 9/12")
	check(not Frac.eq(2, 3, 3, 4), "2/3 != 3/4")
	check(Frac.family_key(6, 8) == "3/4", "6/8 simplifies to 3/4")
	check(Frac.gcd(12, 18) == 6, "gcd")
	print("passed=%d failed=%d" % [passed, failed])
	quit(1 if failed > 0 else 0)
