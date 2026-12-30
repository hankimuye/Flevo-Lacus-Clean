extends RefCounted
## A second reading of one clock. Map the first 85 seconds with 05N and
## the following 125 seconds here. At a stop, interpolate clock time
## directly instead of inverting a repeated calendar date.
const LENGTH:=210.
const START:=85.
const OPEN:=148.
const TRAFFIC:=152.3
const REGIONAL:=197.
const PORT:=[[0.,1850.],[9.,1856.40],[11.,1856.82],[15.,1877.],[16.5,1878.],
	[21.,1902.],[23.,1903.],[24.,1907.],[34.,1927.]]
const WOODS:=[[0.,1958.],[6.5,1960.5],[11.,1962.5],[17.5,1965.]]
const A6:=[[0.,1970.66],[6.,1972.65],[8.6,1973.26],[14.,1974.9]]
var outbound:Array
var home:Array
var finish:Array
var hold:Array

func setup(app)->void:
	outbound=[[START,app.board.dates[8]],[91.,1945.],[96.,1948.6],[102.,1953.7],[112.,1959.9],
		[116.,1962.],[123.,1965.5],[131.,1967.91],[140.,1969.45],[146.,1970.22],[OPEN,app.S.K_OPEN]]
	hold=[[OPEN,app.CEREMONY],[TRAFFIC,app.FINISH]]
	home=[[TRAFFIC,app.S.K_OPEN],[158.3,1970.75],[164.,1972.93],[169.,1976.],
		[177.,1979.5],[182.,1981.5],[185.,1984.],[193.,1996.],[REGIONAL,2000.]]
	finish=[[REGIONAL,app.REGIONAL_CLOCK],[198.,app.URK_CLOCK],[LENGTH,app.TODAY_CLOCK]]

func clock(app,s:float)->float:
	if s>=REGIONAL:return app._between(finish,s)
	if s>=OPEN and s<=TRAFFIC:return app._between(hold,s)
	var after:=s>TRAFFIC
	var t:float=app._between(home if after else outbound,s)
	return maxf(app.FINISH if after else 47.,app._between(app.clock_knots,t,1))

func seconds(app,c:float)->float:
	if c>=app.REGIONAL_CLOCK:return app._between(finish,c,1)
	if c>=app.CEREMONY and c<=app.FINISH:return app._between(hold,c,1)
	return app._between(home if c>app.FINISH else outbound,app._between(app.clock_knots,c),1)

func regional_step(app,dt:float)->float:
	var t:float=app._between(app.clock_knots,app.work_clock)
	for part in [PORT,WOODS,A6]:
		if t<part[0][1] or t>=part[-1][1]-.00000001:continue
		var goal:float=app._between(part,app._between(part,t,1)+dt)
		return app._between(app.clock_knots,goal,1)-app.work_clock
	return -1.
