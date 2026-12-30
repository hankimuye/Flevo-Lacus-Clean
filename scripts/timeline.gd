extends RefCounted

# Astronomical year numbering, with Gregorian day fractions for modern dates.
const START := -199999.0
const MODERN := 1850.0
const END := 2026.0 + 354.0 / 365.0
const POSITIONS := [0.0, 0.25, 0.45, 0.60, 0.70, 0.87, 0.95, 1.0]
const YEARS := [START, -9999.0, 1.0, MODERN, 1930.0, 1975.0, 2015.0, END]
const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
const MONTH_DAYS := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

static func is_leap(year: int) -> bool:
	return year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)

static func days_in_year(year: int) -> int:
	return 366 if is_leap(year) else 365

static func day_of_year(year: int, month: int, day: int) -> int:
	var ordinal := day - 1
	for m in range(1, month):
		ordinal += MONTH_DAYS[m - 1]
		if m == 2 and is_leap(year):
			ordinal += 1
	return ordinal

static func date_value(year: int, month: int, day: int) -> float:
	return float(year) + float(day_of_year(year, month, day)) / float(days_in_year(year))

static func modern_day(value: float) -> Dictionary:
	var year := int(floor(value))
	var days := days_in_year(year)
	var ordinal := clampi(int(floor((value - year) * days + 0.0000001)), 0, days - 1)
	return {"year": year, "ordinal": ordinal}

static func canonical(value: float) -> float:
	var t := clampf(value, START, END)
	if t < MODERN:
		return t
	var d := modern_day(t)
	return float(d.year) + float(d.ordinal) / float(days_in_year(d.year))

static func date_from_slider(value: float) -> float:
	var p := clampf(value, 0.0, 1.0)
	for i in range(POSITIONS.size() - 1):
		if p <= POSITIONS[i + 1]:
			var u: float = (p - POSITIONS[i]) / (POSITIONS[i + 1] - POSITIONS[i])
			return canonical(lerpf(YEARS[i], YEARS[i + 1], u))
	return END

static func slider_from_date(value: float) -> float:
	var t := clampf(value, START, END)
	for i in range(YEARS.size() - 1):
		if t <= YEARS[i + 1]:
			var u: float = (t - YEARS[i]) / (YEARS[i + 1] - YEARS[i])
			return lerpf(POSITIONS[i], POSITIONS[i + 1], u)
	return 1.0

static func display_date(value: float) -> String:
	var t := canonical(value)
	var year := int(floor(t))
	if year <= 0:
		return "%d BCE" % (1 - year)
	if t < MODERN:
		return "%d CE" % year
	var d := modern_day(t)
	var ordinal: int = d.ordinal
	for m in range(12):
		var length: int = MONTH_DAYS[m] + (1 if m == 1 and is_leap(year) else 0)
		if ordinal < length:
			return "%d %s %d" % [ordinal + 1, MONTHS[m], year]
		ordinal -= length
	return "%d CE" % year

static func shift_days(value: float, count: int) -> float:
	var d := modern_day(value)
	var y: int = d.year
	var ordinal: int = d.ordinal + count
	while ordinal < 0:
		y -= 1
		ordinal += days_in_year(y)
	while ordinal >= days_in_year(y):
		ordinal -= days_in_year(y)
		y += 1
	return canonical(float(y) + float(ordinal) / float(days_in_year(y)))

static func step_date(value: float, direction: int, count: int = 1) -> float:
	var t := canonical(value)
	# Re-evaluate the active segment at each step, clamping to its boundary.
	for _i in range(count):
		if direction > 0:
			if t < -9999.0:
				t = minf(t + 100.0, -9999.0)
			elif t < 1.0:
				t = minf(t + 10.0, 1.0)
			elif t < MODERN:
				t = minf(t + 1.0, MODERN)
			else:
				t = shift_days(t, 1)
		else:
			if t > MODERN:
				t = shift_days(t, -1)
			elif t > 1.0:
				t = maxf(t - 1.0, 1.0)
			elif t > -9999.0:
				t = maxf(t - 10.0, -9999.0)
			else:
				t = maxf(t - 100.0, START)
	return canonical(t)
