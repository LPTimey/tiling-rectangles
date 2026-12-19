
function getObj(width, height, mtlFilename) {
    return `mtllib ${mtlFilename}

# Vertex data (left<-0->right in<-0->out up<-0->down)
v -${width / 2} 0 ${height / 2} # Bottom Left
v ${width / 2} 0 ${height / 2} # Bottom Right
v ${width / 2} 0 -${height / 2} # Top Right
v -${width / 2} 0 -${height / 2} # Top Left

# Normal (+Y Up)
vn 0 1 0

# UV coordinates
vt 0 0 # Bottom Left
vt 1 0 # Bottom Right
vt 1 1 # Top Right
vt 0 1 # Top Left

usemtl image_material

# Faces (Vertex/UV/Normal)
f 1/1/1 2/2/1 3/3/1 4/4/1
`;
}

function getMtl(imagePath) {
    return `newmtl image_material
Ka 1.0 1.0 1.0
Kd 1.0 1.0 1.0
Ks 0.0 0.0 0.0
d 1.0
illum 0
map_Kd ${imagePath}
`;
}