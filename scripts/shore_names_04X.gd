extends Control
## Screen-readable pointers, projected from the same camera as the terrain.
## The bult uses a schematic high shoulder. The inland water points into
## a verified class-4 area in the 1652 map, even while viewing 1850.
const INLAND_CELL:=Vector2i(216,145)
const INLAND:=Vector3(515,0,255)
const SHOULDER:=Vector3(-590,133,495)
var chart
var water:=Vector2.ZERO
var till:=Vector2.ZERO
var show_water:=false
var alpha:=0.
var boxes:Array[Rect2]=[]

func configure(target)->void:
	chart=target
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	hide()

func aim(camera:Camera3D,where:Vector3)->Vector2:
	return camera.unproject_position(where)*size/Vector2(chart.RES)

func update_positions()->void:
	var model=chart.late
	visible=chart.active and (chart.new_period or chart.switching) and chart.shown_source=="model" and model.line!=0 and chart.depth>.836
	if not visible:return
	alpha=smoothstep(.836,.974,chart.depth)*smoothstep(.68,1.,chart.map_part)
	show_water=model.line==1652
	till=aim(model.camera,SHOULDER)
	water=aim(model.camera,INLAND+Vector3.UP*18.*smoothstep(.36,.78,model.phase))
	queue_redraw()

func _draw()->void:
	if not visible or alpha<.001:return
	boxes.clear()
	_tag("Keileembult",till,Vector2(-94,-98),Color("#c1eee0"))
	if show_water:_tag("Binnenwater op kaart 1652",water,Vector2(103,101),Color("#ffe397"))

func _tag(title:String,p:Vector2,offset:Vector2,tint:Color)->void:
	var font:=ThemeDB.fallback_font
	var width:=ceilf(font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)+24.
	var centre:=p+offset
	centre.x=clampf(centre.x,16.+width*.5,size.x-16.-width*.5)
	centre.y=clampf(centre.y,71.,size.y-84.)
	var box:=Rect2((centre-Vector2(width*.5,15)).round(),Vector2(width,30))
	boxes.append(box)
	var ink:=Color("#142d37")
	var tip:=centre-Vector2(0,signf(offset.y)*14.)
	draw_line(p,tip,Color(ink,.90*alpha),3.,true)
	draw_line(p,tip,Color(tint,alpha),1.3,true)
	draw_circle(p,5.,Color(ink,alpha),true,-1.,true)
	draw_circle(p,3.,Color(tint,alpha),true,-1.,true)
	var style:=StyleBoxFlat.new()
	style.bg_color=Color(ink,.92*alpha)
	style.set_corner_radius_all(6)
	draw_style_box(style,box)
	draw_string(font,box.position+Vector2(0,20),title,HORIZONTAL_ALIGNMENT_CENTER,width,15,Color(tint,alpha))
