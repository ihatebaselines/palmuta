extends AStar3D
# Ground-floor aisles measured against plan.gd. Nodes along the bar and around
# the central tables give two ways past someone standing in the main aisle.
const SPOTS=[
	Vector2(-5.36,-1.69),Vector2(-5.34,-.87),Vector2(-5.86,.89),
	Vector2(-4.53,-.89),Vector2(-2.87,-.85),Vector2(-1.39,-.95),
	Vector2(-1.4,.75),Vector2(-1.38,2.38),Vector2(-3.13,2.43),
	Vector2(.0,2.44),Vector2(1.24,1.59),Vector2(3.19,2.29),
	Vector2(4.16,1.9),Vector2(4.18,-.34),Vector2(3.19,-1.32),
	Vector2(1.42,-1.07),Vector2(1.39,.65),Vector2(0.,-1.08),
	Vector2(-6.03,-.83),Vector2(.81,1.66),Vector2(2.84,1.59)]
const STOPS=[0,2,4,6,8,11,13,15,17]
var rng=RandomNumberGenerator.new()
var recent=[]
var danger=Vector3.INF

func _init():
	rng.randomize()
	for i in SPOTS.size():add_point(i,Vector3(SPOTS[i].x,.006,SPOTS[i].y))
	for chain in [[0,1,3,4,5,6,7,9,19,10,20,11,12,13,14,15,17,5],[0,18,2,1,18],[7,8],[10,16,15]]:
		for i in range(1,chain.size()):connect_points(chain[i-1],chain[i])

func _compute_cost(a:int,b:int)->float:
	var x=get_point_position(a)
	var y=get_point_position(b)
	var gap=danger.distance_to(Geometry3D.get_closest_point_to_segment(danger,x,y))
	return x.distance_to(y)+5.*(1.-smoothstep(.15,1.18,gap))

# A specific errand still uses the same measured aisles and corner tangents.
func decide(start,here,scared,tired,goal=-1,trust=0.):
	danger=here
	var origin=get_closest_point(start)
	var best=-INF
	var pick=0
	var route=PackedVector3Array()
	for id in STOPS if goal<0 else [goal]:
		if id==origin:continue
		var place=get_point_position(id)
		var dist=start.distance_to(place)
		var gap=here.distance_to(place)
		if goal<0 and (gap<1.6 or (scared and dist<1.9)):continue
		var path=get_point_path(origin,id)
		if path.is_empty():continue
		var length=0.
		var nearest=INF
		for i in range(1,path.size()):
			length+=path[i-1].distance_to(path[i])
			nearest=minf(nearest,here.distance_to(Geometry3D.get_closest_point_to_segment(here,path[i-1],path[i])))
		var score=rng.randf_range(.0,.57)-.075*length
		if id in recent:score-=1.
		if scared:
			score+=minf(gap,4.)*.52-.53*absf(length-3.1)
		else:
			score+=.54*(1.-smoothstep(2.,6.,gap))
			if id==0:score+=tired*2.7
			if trust>=.4:score+=trust*1.35*(1.-smoothstep(1.7,4.5,gap))
		score-=6.*(1.-smoothstep(.25,1.14,nearest))
		if score>best:
			best=score
			pick=id
			route=path
	if route.size()<2:return null
	recent.push_back(pick)
	if recent.size()>2:recent.pop_front()
	var trail=Curve3D.new()
	trail.bake_interval=.04
	if start.distance_to(route[0])>.2:trail.add_point(start)
	else:route[0]=start
	for i in route.size():
		var tangent=Vector3.ZERO
		if i>0 and i<route.size()-1:
			tangent=route[i-1].direction_to(route[i+1])*.184
		trail.add_point(route[i],-tangent,tangent)
	return trail
