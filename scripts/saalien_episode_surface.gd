extends MeshInstance3D
## The POC-03L illustrative surface on the inherited regional mesh.
## This node has no clock, camera, or user interface.
const ROOT := "res://data_saalien_relative_motion/"
const MANIFEST_SHA := "d784912741a16a9864d43e2a9095d9f1db967420a4a2e8b9238d7bc137c984ef"
const CELLS := 400
var material := ShaderMaterial.new()
var threshold_min:float
var threshold_max:float
var ramp:float
var threshold:float
var progress := 0.0
var centre_peak:float
var centre_arrival:float
var centre_cells := PackedFloat32Array()
var ready_ok := false

func configure(ice:Node3D)->bool:
	visible=false
	if FileAccess.get_sha256(ROOT+"manifest.json")!=MANIFEST_SHA:return false
	var m=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if not m is Dictionary or m.get("status")!="illustrative_relative_only":return false
	if int(m.grid.cells)!=CELLS or float(m.grid.spacing_m)!=ice.PITCH:return false
	if m.source_mask_sha256!=ice.manifest.anchors[2].fields.ice.sha256 or m.source_height_sha256!=ice.manifest.anchors[2].height.sha256:return false
	var c:PackedByteArray=ice._checked(ROOT,m.cell_field,CELLS*CELLS*16)
	var v:PackedByteArray=ice._checked(ROOT,m.vertex_field,(CELLS+1)*(CELLS+1)*16)
	var bg:PackedByteArray=ice._checked(ROOT,m.background,CELLS*CELLS*3)
	if c.is_empty() or v.is_empty() or bg.is_empty():return false
	threshold_min=float(m.threshold_min)
	threshold_max=float(m.threshold_max)
	ramp=float(m.front_relief_ramp)
	var centre:=(200*(CELLS+1)+200)*16
	centre_peak=v.decode_float(centre)
	centre_arrival=v.decode_float(centre+4)
	for cy in [199,200]:
		for cx in [199,200]:centre_cells.append(c.decode_float((cy*CELLS+cx)*16+4))
	# Share the exact 320,000-triangle static regional topology.
	mesh=ice.motion_surface.mesh
	custom_aabb=ice.motion_surface.custom_aabb
	material.shader=preload("res://shaders/saalien_relative_motion.gdshader")
	material.set_shader_parameter("cell_field",ImageTexture.create_from_image(Image.create_from_data(CELLS,CELLS,false,Image.FORMAT_RGBAF,c)))
	material.set_shader_parameter("vertex_field",ImageTexture.create_from_image(Image.create_from_data(CELLS+1,CELLS+1,false,Image.FORMAT_RGBAF,v)))
	material.set_shader_parameter("background_map",ImageTexture.create_from_image(Image.create_from_data(CELLS,CELLS,false,Image.FORMAT_RGB8,bg)))
	material.set_shader_parameter("front_relief_ramp",ramp)
	material_override=material
	ready_ok=true
	select_progress(0)
	return true

func select_progress(p:float)->void:
	if not ready_ok or not is_finite(p):return
	progress=clampf(p,0,1)
	threshold=lerpf(threshold_min,threshold_max,1.0-absf(2.0*progress-1.0))
	material.set_shader_parameter("front_threshold",threshold)

func centre_height()->float:
	return centre_peak*smoothstep(0.0,ramp,threshold-centre_arrival)

func covered_at_urk()->int:
	var covered:=0
	for cost in centre_cells:
		if threshold>=cost:covered+=1
	return covered
