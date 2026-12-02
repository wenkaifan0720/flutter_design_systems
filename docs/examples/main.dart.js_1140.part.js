((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
kC(d,e,f,g,h,i,j,k,l,m,n,o){var x,w,v=null
if(i==null)x=f!=null?new B.ac(f,v,v,v,v,v,v,C.R):v
else x=i
if(o!=null||l!=null){w=g==null?v:g.Dn(l,o)
if(w==null)w=B.df(l,o)}else w=g
return new A.JM(e,d,n,x,k,w,h,j,v,m)},
a22:function a22(d,e){this.a=d
this.b=e},
agJ:function agJ(d,e){this.a=d
this.b=e},
JM:function JM(d,e,f,g,h,i,j,k,l,m){var _=this
_.r=d
_.w=e
_.x=f
_.y=g
_.z=h
_.Q=i
_.c=j
_.d=k
_.e=l
_.a=m},
cmm:function cmm(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.cb$=d
_.ao$=e
_.c=_.a=null},
eZy:function eZy(){},
eZz:function eZz(){},
eZA:function eZA(){},
eZB:function eZB(){},
eZC:function eZC(){},
eZD:function eZD(){},
eZE:function eZE(){},
eZF:function eZF(){},
knv(){var x=new Float64Array(4)
x[3]=1
return new A.Rz(x)},
Rz:function Rz(d){this.a=d}},E
B=c[0]
C=c[2]
D=c[219]
A=a.updateHolder(c[173],A)
E=c[192]
A.a22.prototype={
j2(d){var x=B.Cx(this.a,this.b,d)
x.toString
return x}}
A.agJ.prototype={
j2(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.uZ(new Float64Array(3)),a3=new B.uZ(new Float64Array(3)),a4=A.knv(),a5=A.knv(),a6=new B.uZ(new Float64Array(3)),a7=new B.uZ(new Float64Array(3))
this.a.b03(a2,a4,a6)
this.b.b03(a3,a5,a7)
x=1-a8
w=a2.pj(x).aN(0,a3.pj(a8))
v=a4.pj(x).aN(0,a5.pj(a8))
u=new Float64Array(4)
t=new A.Rz(u)
t.iP(v)
t.mx()
s=a6.pj(x).aN(0,a7.pj(a8))
x=new Float64Array(16)
v=new B.eR(x)
r=u[0]
q=u[1]
p=u[2]
o=u[3]
n=r+r
m=q+q
l=p+p
k=r*n
j=r*m
i=r*l
h=q*m
g=q*l
f=p*l
e=o*n
d=o*m
a0=o*l
a1=w.a
x[0]=1-(h+f)
x[1]=j+a0
x[2]=i-d
x[3]=0
x[4]=j-a0
x[5]=1-(k+f)
x[6]=g+e
x[7]=0
x[8]=i+d
x[9]=g-e
x[10]=1-(k+h)
x[11]=0
x[12]=a1[0]
x[13]=a1[1]
x[14]=a1[2]
x[15]=1
x=s.a
v.rK(x[0],x[1],x[2],1)
return v}}
A.JM.prototype={
p(){return new A.cmm(null,null)}}
A.cmm.prototype={
lA(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.eZy()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.eZz()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.eZA()))
v.db=w.a(d.$3(v.db,v.a.z,new A.eZB()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.eZC()))
w=v.dy
v.a.toString
v.dy=x.a(d.$3(w,null,new A.eZD()))
w=v.fr
v.a.toString
v.fr=y.w.a(d.$3(w,null,new A.eZE()))
w=v.fx
v.a.toString
v.fx=u.a(d.$3(w,null,new A.eZF()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.giy(),n=q.CW
n=n==null?p:n.bm(o.gu())
x=q.cx
x=x==null?p:x.bm(o.gu())
w=q.cy
w=w==null?p:w.bm(o.gu())
v=q.db
v=v==null?p:v.bm(o.gu())
u=q.dx
u=u==null?p:u.bm(o.gu())
t=q.dy
t=t==null?p:t.bm(o.gu())
s=q.fr
s=s==null?p:s.bm(o.gu())
r=q.fx
r=r==null?p:r.bm(o.gu())
return B.aZ(n,q.a.r,C.w,p,u,w,v,p,p,t,x,s,r,p)}}
A.Rz.prototype={
iP(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.dT(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
b8v(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.dT(r)
r[3]=x*0.5
x=0.5/x
r[0]=(s[5]-s[7])*x
r[1]=(s[6]-s[2])*x
r[2]=(s[1]-s[3])*x}else{if(r<q)w=q<p?2:1
else w=r<p?2:0
v=(w+1)%3
u=(w+2)%3
r=w*3
q=v*3
p=u*3
x=Math.sqrt(s[r+w]-s[q+v]-s[p+u]+1)
t=this.a
t.$flags&2&&B.dT(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
mx(){var x,w,v,u=Math.sqrt(this.gXS())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.dT(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gXS(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gag(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
pj(d){var x=new Float64Array(4),w=new A.Rz(x)
w.iP(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
ba(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcnR(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.ba(g,a4)
x=C.i.ba(d,a1)
w=C.i.ba(e,a2)
v=C.i.ba(f,a3)
u=C.i.ba(g,a3)
t=C.i.ba(e,a1)
s=C.i.ba(f,a4)
r=C.i.ba(d,a2)
q=C.i.ba(g,a2)
p=C.i.ba(f,a1)
o=C.i.ba(d,a3)
n=C.i.ba(e,a4)
m=C.i.ba(g,a1)
l=C.i.ba(d,a4)
k=C.i.ba(e,a3)
j=C.i.ba(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.Rz(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.Rz){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga1(d){return B.cE(this.a)},
aN(d,e){var x,w=new Float64Array(4),v=new A.Rz(w)
v.iP(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b2(d,e){var x,w=new Float64Array(4),v=new A.Rz(w)
v.iP(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
t(d,e){return this.a[e]},
Z(d,e,f){var x=this.a
x.$flags&2&&B.dT(x)
x[e]=f},
G(d){var x=this.a
return B.at(x[0])+", "+B.at(x[1])+", "+B.at(x[2])+" @ "+B.at(x[3])}}
var z=a.updateTypes(["yg(@)","EN(@)","a22(@)","agJ(@)"])
A.eZy.prototype={
$1(d){return new E.yg(y.k.a(d),null)},
$S:z+0}
A.eZz.prototype={
$1(d){return new D.EN(y.m.a(d),null)},
$S:z+1}
A.eZA.prototype={
$1(d){return new B.B0(y.r.a(d),null)},
$S:319}
A.eZB.prototype={
$1(d){return new B.B0(y.r.a(d),null)},
$S:319}
A.eZC.prototype={
$1(d){return new A.a22(y.a.a(d),null)},
$S:z+2}
A.eZD.prototype={
$1(d){return new D.EN(y.m.a(d),null)},
$S:z+1}
A.eZE.prototype={
$1(d){return new A.agJ(y.E.a(d),null)},
$S:z+3}
A.eZF.prototype={
$1(d){return new E.yg(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bf,[A.a22,A.agJ])
w(A.JM,B.qu)
w(A.cmm,B.pR)
x(B.cO,[A.eZy,A.eZz,A.eZA,A.eZB,A.eZC,A.eZD,A.eZE,A.eZF])
w(A.Rz,B.U)})()
B.ck(b.typeUniverse,JSON.parse('{"a22":{"bf":["E"],"br":["E"],"br.T":"E","bf.T":"E"},"agJ":{"bf":["eR"],"br":["eR"],"br.T":"eR","bf.T":"eR"},"JM":{"k":[],"b":[]},"cmm":{"m":["JM"]}}'))
var y=(function rtii(){var x=B.H
return{k:x("kB"),a:x("E"),r:x("it"),m:x("f8"),E:x("eR"),b:x("yg?"),e:x("a22?"),d:x("B0?"),f:x("EN?"),w:x("agJ?")}})()};
(a=>{a["zvgwbQr5PVMX4nnDSFMiASMWNcs="]=a.current})($__dart_deferred_initializers__);