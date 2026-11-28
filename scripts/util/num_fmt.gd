class_name NumFmt
extends RefCounted

const SUFFIX := ["", "K", "M", "B", "T", "Qa", "Qi"]

static func fmt(v: float) -> String:
	var i := 0
	while v >= 1000.0 and i < SUFFIX.size() - 1:
		v /= 1000.0
		i += 1
	if i == 0:
		return str(snappedf(v, 0.1))
	return "%.2f%s" % [v, SUFFIX[i]]
