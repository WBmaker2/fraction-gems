# scripts/frac.gd — 분수 값 비교·약분 순수 함수 (보드 UI와 분리)
class_name Frac

## 두 정수의 최대공약수 (0이 들어오면 1을 돌려줌)
static func gcd(a: int, b: int) -> int:
	a = abs(a)
	b = abs(b)
	while b != 0:
		var t := b
		b = a % b
		a = t
	return a if a != 0 else 1

## 두 분수의 값이 같은가? — 부동소수 금지, 정수 교차곱 사용
static func eq(a_num: int, a_den: int, b_num: int, b_den: int) -> bool:
	return a_num * b_den == b_num * a_den

## 기약분수 키 ("1/2", "3/4") — 등치 가족 ID
static func family_key(num: int, den: int) -> String:
	var g := gcd(num, den)
	@warning_ignore("integer_division")
	return "%d/%d" % [num / g, den / g]

## 화면·로그용 분수 표기 ("2/4")
static func label(num: int, den: int) -> String:
	return "%d/%d" % [num, den]
