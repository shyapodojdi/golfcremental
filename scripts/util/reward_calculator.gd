class_name RewardCalculator
extends RefCounted

static func compute(base: float, multiplier: float, route_len: float,
		ref_len: float, shots: int, min_route: float) -> float:
	var route := maxf(route_len / maxf(ref_len, 1.0), min_route)
	return base * multiplier * route / float(maxi(shots, 1)) 
