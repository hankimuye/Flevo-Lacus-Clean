extends "res://scripts/orbit_region_05M.gd"
## Visual relief at two scales. Water, the ice envelope and the local
## Urk scene remain governed by their own original fields.
const RIDGE_DIR:="res://data_ruggen_05Q/"
const RIDGE_META:="4e292a96851c2648606e6a0fcfc9e5b34abf3705189b1d85f4ddb7713a5e6a3c"
const NEIGHBOURS:=Vector3(5790.,23700.,-1720.)
const RANGES:=Vector3(-3400.,151000.,8450.)
# Offsets in screen pixels keep the names beside the associated ridges.
const PLATES:={
	"Tollebeek":[6816.,-2398.,0.,-37.],
	"Schokland":[11936.,1602.,0.,36.],
	"Vollenhove":[26976.,-1118.,0.,27.],
	"Gaasterland":[-3500.,-22800.,0.,-45.],
	"Wieringen":[-41504.,-28318.,0.,33.],
	"Texel":[-53024.,-42878.,-39.,-34.],
	"Steenwijk":[30900.,-18398.,-13.,-42.],
	"Veluwe":[28600.,32100.,52.,13.],
	"Het Gooi":[-27264.,44962.,-80.,-2.],
	"Utrechtse Heuvelrug":[-18144.,61922.,-137.,5.]
}
var ridge_labels:Dictionary={}
var ridge_state:=Vector2.ZERO

func configure()->bool:
	if not super.configure():return false
	var path:=RIDGE_DIR+"manifest.json"
	if FileAccess.get_sha256(path)!=RIDGE_META:return false
	var info=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not info is Dictionary or info.format!="flevo-ruggen-v1" or info.size!=2048:return false
	if info.green.extent_m!=262144 or info.green.source_class!=8 or info.green.sample_cells.size()!=12:return false
	path=RIDGE_DIR+info.file
	if FileAccess.get_sha256(path)!=info.sha256:return false
	var bytes:=FileAccess.get_file_as_bytes(path)
	if bytes.size()!=2048*2048*2:return false
	modern=_ridge_texture(bytes)
	if not modern:return false
	for title in PLATES:
		var l:=_label(title,Color("#fff6e2"),15.2)
		l.hide()
		ridge_labels[title]=l
	return true

func _ridge_texture(bytes:PackedByteArray)->ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(2048,2048,false,Image.FORMAT_RG8,bytes))

func _mix_ridges(weight:float,regional:float)->void:
	ridge_state=Vector2(weight,regional)
	if paint and paint.shader!=GROUND_SHADER:paint.set_shader_parameter("ridge_mix",ridge_state)

func _clear_plates()->void:
	for l:Label3D in ridge_labels.values():l.hide()

func end_overview()->void:
	super.end_overview()
	_mix_ridges(0.,0.)
	_clear_plates()

func set_year(t:float)->void:
	if not is_finite(t):return
	super.set_year(t)
	if stage>=0.:return
	_clear_plates()
	if t<MODEL_START or t>=JOIN:_mix_ridges(0.,0.)
	else:_mix_ridges(1.,1.)

func set_stage(p:float)->void:
	if not is_finite(p):return
	super.set_stage(p)
	# Expose the other components as the ice uncovers them. The Urk
	# footprint itself only grows in the 05G standstill interval.
	_mix_ridges(smoothstep(.541,.602,stage),smoothstep(.84,.856,stage))

func _northern_frame()->Vector3:
	if stage<=.84:return super._northern_frame()
	if stage<.871:return _interpolate(URK_VIEW,NEIGHBOURS,smoothstep(.84,.856,stage))
	if stage<.952:return _interpolate(NEIGHBOURS,RANGES,smoothstep(.871,.923,stage))
	return _interpolate(RANGES,OVERVIEW,smoothstep(.952,1.,stage))

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	super.project_frame(frame,angle,depth)
	_clear_plates()
	if stage<=.84 or stage>=.971:return
	var extent:=camera.size
	var live:=smoothstep(.840,.855,stage)*(1.-smoothstep(.952,.971,stage))
	# The old 2048-pixel coastline texture was tuned for a full
	# continental view. At this scale use a light orientation stroke.
	if coast_on:
		var stroke:=.80*smoothstep(115000.,415000.,extent)
		stroke=maxf(stroke,.40*live*smoothstep(115000.,149000.,extent))
		paint.set_shader_parameter("line_alpha",stroke)
	var urk:Label3D=labels.urk
	var anchor:=Vector3(-1750.,380.,260.)
	var goal:=Vector3.ZERO-camera.basis.x*(extent/720.*25.)-camera.basis.y*(extent/720.*23.)
	urk.position=anchor.lerp(goal,smoothstep(.872,.912,stage))
	# Restore the continental placement continuously on departure.
	urk.position=urk.position.lerp(Vector3(0.,400.,0.).lerp(anchor,focus),smoothstep(.952,.971,stage))
	var boxes:Array[Rect2]=[]
	if urk.visible:boxes.append(Rect2(camera.unproject_position(urk.position)-Vector2(23.,12.),Vector2(46.,24.)))
	for title in PLATES:
		var a:Array=PLATES[title]
		var l:Label3D=ridge_labels[title]
		var weight:=live
		if title in ["Tollebeek","Schokland"]:
			weight*=1.-smoothstep(32100.,66700.,extent)
		else:
			var start:float={"Vollenhove":.865,"Steenwijk":.899,"Gaasterland":.901,"Wieringen":.902,"Texel":.913}.get(title,.892)
			weight*=smoothstep(start,start+.011,stage)
		if weight<=0.:continue
		var point:=Vector3(a[0],0.,a[1])
		var pos:=camera.unproject_position(point)+Vector2(a[2],a[3])
		var size_px:=Vector2(10.+title.length()*10.4,26.)
		var box:=Rect2(pos-size_px*.5,size_px)
		weight*=smoothstep(0.,28.,minf(minf(box.position.x-18.,1262.-box.end.x),minf(box.position.y-64.,649.-box.end.y)))
		for other:Rect2 in boxes:
			var gap:Vector2=(pos-other.get_center()).abs()-(size_px+other.size)*.5
			weight=minf(weight,smoothstep(0.,12.,maxf(gap.x,gap.y)))
		if weight<=0.:continue
		boxes.append(box)
		l.position=point+(camera.basis.x*a[2]-camera.basis.y*a[3])*(extent/720.)
		l.pixel_size=15.1*extent/22960.
		l.modulate.a=weight
		l.outline_modulate.a=weight
		l.show()
