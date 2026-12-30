extends RefCounted
## Keep model times, civil BCE years and the undated ice advance separate.
## Interpolate display weights only. No interpolation of categorical raster IDs.
const PATH:="res://data_vegetation_06C/sequence.json"
const HASH:="b93921576e8794aab7c605a5ac358427d234365af7061e4c2b203b6f729c36cb"
const ROOT:="res://data_layers/"
var records:Dictionary
var anchors:Array[Dictionary]=[]
var weights:Array[Vector4]=[]
var bins:PackedFloat64Array
var regional:Array[Dictionary]=[]
var deer_window:PackedFloat64Array

func configure()->bool:
	if FileAccess.get_sha256(PATH)!=HASH:return false
	var data=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not data is Dictionary or data.format!="flevo-vegetation-06C-v1":return false
	if FileAccess.get_sha256(ROOT+"regional.json")!=data.regional.sha256:return false
	var atlas=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"regional.json"))
	if atlas.anchors.size()!=data.regional.ka_bp.size():return false
	for i in atlas.anchors.size():
		var age:=int(data.regional.ka_bp[i])
		var source:Dictionary=atlas.anchors[i]
		if source.id!="ice"+str(age):return false
		var t:=1950.-age*1000.
		if age==202:t=-199999.
		# The 150 ka composite is an undated visual anchor only.
		regional.append({"id":source.id,"t":t,"dated":age!=150,"file":source.fields.vegetation})
	for row in data.sequence:
		var t:=1.-float(row.bce)
		if not bins.is_empty() and t<=bins[-1]:return false
		if row.style.size()!=4 or row.locator.is_empty():return false
		var v:=Vector4.ZERO
		for j in 4:
			var level:=float(row.style[j])
			if level<0. or level>3. or floorf(level)!=level:return false
			v[j]=level/3.
		bins.append(t)
		weights.append(v)
		anchors.append(row)
	for bce in data.wildlife[0].illustration_bce:deer_window.append(1.-float(bce))
	records=data
	return bins.size()==10 and bins[0]==-8999. and bins[-1]==-1499. and deer_window.size()==4

# Used only on demand. The continental grids describe possible biomes,
# not an observation of tree cover in the village or a wildlife census.
func model_grid(i:int)->PackedByteArray:
	if i<0 or i>=regional.size():return PackedByteArray()
	var f:Dictionary=regional[i].file
	if FileAccess.get_sha256(ROOT+f.name)!=f.sha256:return PackedByteArray()
	var bytes:=FileAccess.get_file_as_bytes(ROOT+f.name)
	return bytes if bytes.size()==400*400 else PackedByteArray()

func context(t:float,stage:float=-1.)->Dictionary:
	if not is_finite(t) or stage>=0. or (t> -188050. and t< -130050.):return {"mode":"undated"}
	if t<bins[0]:
		if t<regional[0].t:return {"mode":"outside"}
		var i:=0
		for j in regional.size():
			if regional[j].dated and regional[j].t<=t:i=j
		var k:=mini(i+1,regional.size()-1)
		if not regional[k].dated:k=i
		return {"mode":"model","left":regional[i].id,"right":regional[k].id}
	if t>bins[-1]:return {"mode":"outside"}
	var k:=clampi(bins.bsearch(t,true)-1,0,bins.size()-2)
	var u:=smoothstep(bins[k],bins[k+1],t)
	# A visual handover at the ends of this pilot, not forest arrival or loss.
	var visibility:=smoothstep(bins[0],bins[0]+320.,t)*(1.-smoothstep(bins[-1]-400.,bins[-1],t))
	var d:=deer_window
	return {"mode":"regional","left":anchors[k].bce,"right":anchors[k+1].bce,"fraction":u,
		"style":weights[k].lerp(weights[k+1],u),"strength":visibility,
		"deer":smoothstep(d[0],d[1],t)*(1.-smoothstep(d[2],d[3],t))}
