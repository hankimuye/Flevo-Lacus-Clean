extends RefCounted
## Resample the 04X signed distances onto the existing 05K lattice once.
## The local affine approximation to the pinned 05K pipeline is checked
## against the source grid in tools/check_urk_05V.py.
const RD:=Transform2D(Vector2(1.00018663,-.00251160),Vector2(.00285010,.99966726),Vector2(-699.88586,554.06903))
const SOURCE:="res://data_local_04X/1652.rgbf"
const SIZE:=513
var combined:PackedFloat32Array

func combine(hydro:String)->ImageTexture:
	var modern:=FileAccess.get_file_as_bytes(hydro).to_float32_array()
	var old:=FileAccess.get_file_as_bytes(SOURCE).to_float32_array()
	if modern.size()!=SIZE*SIZE*4 or old.size()!=330*240*3:return null
	for row in SIZE:
		var first:=RD*Vector2(-1344.,row*8.-2304.)
		for col in SIZE:
			var uv:=(first+RD.x*float(col*8)+Vector2(1645.,1195.))*.1
			var x:=floori(uv.x)
			var z:=floori(uv.y)
			var i:=(row*SIZE+col)*4
			modern[i+1]=modern[i]
			if x<0 or x>=329 or z<0 or z>=239:continue
			var j:=(z*330+x)*3
			var a:=lerpf(old[j],old[j+3],uv.x-x)
			var b:=lerpf(old[j+990],old[j+993],uv.x-x)
			modern[i]=lerpf(a,b,uv.y-z)
	combined=modern
	var img:=Image.create_from_data(SIZE,SIZE,false,Image.FORMAT_RGBAF,modern.to_byte_array())
	return ImageTexture.create_from_image(img)
