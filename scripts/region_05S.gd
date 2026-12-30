extends "res://scripts/region_05Q.gd"
## Place the names beside the two 05Q control areas. Always start at the
## inherited positions, so a turn or a rewind never accumulates offsets.
func project_frame(frame:Vector3,angle:float,depth:float)->void:
	super.project_frame(frame,angle,depth)
	if year<FINAL or year>=-2749.:return
	var approach:=smoothstep(.56,.80,source_part) if year<JOIN else 1.
	var amount:=approach*(1.-smoothstep(-3849.,-2749.,year))*smoothstep(13500.,26000.,camera.size)
	if amount<=0.:return
	var unit:=camera.size/720.
	var urk:=Vector3(896.,400.,-768.)
	var sch:=Vector3(11904.,210.,1664.)
	var uk:Label3D=labels.urk
	var sk:Label3D=labels.sch
	uk.position=uk.position.lerp(urk+(-camera.basis.x*23.+camera.basis.y*22.)*unit,amount)
	# At southerly screen positions move beside the hill before lifting
	# the name clear of the bottom controls. Keep the map itself fixed.
	var row:=camera.unproject_position(sch).y
	var dx:=12.+58.*smoothstep(550.,588.,row)
	var dy:=-22.+47.*smoothstep(588.,622.,row)
	dy=row-clampf(row-dy,85.,626.)
	sk.position=sk.position.lerp(sch+(camera.basis.x*dx+camera.basis.y*dy)*unit,amount)
	# The base class culled the old position before the screen offset.
	# Respect its fades at the start of the flight and outside this era.
	var ink:=sk.modulate.a if sk.visible else 0.
	var at:=camera.unproject_position(sk.position)
	var anchor:=camera.unproject_position(sch)
	var on_map:=smoothstep(0.,10.,minf(minf(anchor.x,1280.-anchor.x),minf(anchor.y,720.-anchor.y)))
	var room:=minf(minf(at.x-61.,1219.-at.x),minf(at.y-72.,639.-at.y))
	var alpha:=lerpf(ink,on_map,amount*(1.-ice_weight))*smoothstep(0.,12.,room)
	sk.visible=alpha>.001
	sk.modulate.a=alpha
	sk.outline_modulate.a=alpha
