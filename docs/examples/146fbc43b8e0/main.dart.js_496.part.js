((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
kO(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.au(f,v,v,v,v,v,v,C.Y):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.Np(l,r)
if(w==null)w=B.dr(l,r)}else w=g
return new A.Tb(e,d,o,x,k,w,n,p,q,h,j,v,m)},
awT:function awT(d,e){this.a=d
this.b=e},
aWx:function aWx(d,e){this.a=d
this.b=e},
Tb:function Tb(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.r=d
_.w=e
_.x=f
_.y=g
_.z=h
_.Q=i
_.as=j
_.at=k
_.ax=l
_.c=m
_.d=n
_.e=o
_.a=p},
eh4:function eh4(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.bY$=d
_.aj$=e
_.c=_.a=null},
jTR:function jTR(){},
jTS:function jTS(){},
jTT:function jTT(){},
jTU:function jTU(){},
jTV:function jTV(){},
jTW:function jTW(){},
jTX:function jTX(){},
jTY:function jTY(){},
tzw(){var x=new Float64Array(4)
x[3]=1
return new A.adP(x)},
adP:function adP(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[339],A)
D=c[348]
E=c[359]
A.awT.prototype={
ma(d){var x=B.NI(this.a,this.b,d)
x.toString
return x}}
A.aWx.prototype={
ma(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.EH(new Float64Array(3)),a3=new B.EH(new Float64Array(3)),a4=A.tzw(),a5=A.tzw(),a6=new B.EH(new Float64Array(3)),a7=new B.EH(new Float64Array(3))
this.a.bPk(a2,a4,a6)
this.b.bPk(a3,a5,a7)
x=1-a8
w=a2.wh(x).az(0,a3.wh(a8))
v=a4.wh(x).az(0,a5.wh(a8))
u=new Float64Array(4)
t=new A.adP(u)
t.j9(v)
t.pU()
s=a6.wh(x).az(0,a7.wh(a8))
x=new Float64Array(16)
v=new B.eC(x)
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
v.my(x[0],x[1],x[2],1)
return v}}
A.Tb.prototype={
p(){return new A.eh4(null,null)}}
A.eh4.prototype={
pT(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.jTR()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.jTS()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.jTT()))
v.db=w.a(d.$3(v.db,v.a.z,new A.jTU()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.jTV()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.jTW()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.jTX()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.jTY()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gle(),n=q.CW
n=n==null?p:n.bz(o.gq())
x=q.cx
x=x==null?p:x.bz(o.gq())
w=q.cy
w=w==null?p:w.bz(o.gq())
v=q.db
v=v==null?p:v.bz(o.gq())
u=q.dx
u=u==null?p:u.bz(o.gq())
t=q.dy
t=t==null?p:t.bz(o.gq())
s=q.fr
s=s==null?p:s.bz(o.gq())
r=q.fx
r=r==null?p:r.bz(o.gq())
return B.bs(n,q.a.r,C.L,p,u,w,v,p,p,t,x,s,r,p)}}
A.adP.prototype={
j9(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.dP(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
c_3(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.dP(r)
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
t.$flags&2&&B.dP(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
pU(){var x,w,v,u=Math.sqrt(this.gaf7())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.dP(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gaf7(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gab(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
wh(d){var x=new Float64Array(4),w=new A.adP(x)
w.j9(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bn(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gdRS(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.bn(g,a4)
x=C.i.bn(d,a1)
w=C.i.bn(e,a2)
v=C.i.bn(f,a3)
u=C.i.bn(g,a3)
t=C.i.bn(e,a1)
s=C.i.bn(f,a4)
r=C.i.bn(d,a2)
q=C.i.bn(g,a2)
p=C.i.bn(f,a1)
o=C.i.bn(d,a3)
n=C.i.bn(e,a4)
m=C.i.bn(g,a1)
l=C.i.bn(d,a4)
k=C.i.bn(e,a3)
j=C.i.bn(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.adP(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.adP){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga9(d){return B.dj(this.a)},
az(d,e){var x,w=new Float64Array(4),v=new A.adP(w)
v.j9(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
bd(d,e){var x,w=new Float64Array(4),v=new A.adP(w)
v.j9(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
u(d,e){return this.a[e]},
a1(d,e,f){var x=this.a
x.$flags&2&&B.dP(x)
x[e]=f},
V(d){var x=this.a
return B.aO(x[0])+", "+B.aO(x[1])+", "+B.aO(x[2])+" @ "+B.aO(x[3])}}
var z=a.updateTypes(["JA(@)","U3(@)","awT(@)","aWx(@)"])
A.jTR.prototype={
$1(d){return new D.JA(y.k.a(d),null)},
$S:z+0}
A.jTS.prototype={
$1(d){return new E.U3(y.m.a(d),null)},
$S:z+1}
A.jTT.prototype={
$1(d){return new B.O2(y.r.a(d),null)},
$S:413}
A.jTU.prototype={
$1(d){return new B.O2(y.r.a(d),null)},
$S:413}
A.jTV.prototype={
$1(d){return new A.awT(y.a.a(d),null)},
$S:z+2}
A.jTW.prototype={
$1(d){return new E.U3(y.m.a(d),null)},
$S:z+1}
A.jTX.prototype={
$1(d){return new A.aWx(y.E.a(d),null)},
$S:z+3}
A.jTY.prototype={
$1(d){return new D.JA(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bz,[A.awT,A.aWx])
w(A.Tb,B.yY)
w(A.eh4,B.zt)
x(B.db,[A.jTR,A.jTS,A.jTT,A.jTU,A.jTV,A.jTW,A.jTX,A.jTY])
w(A.adP,B.ac)})()
B.ci(b.typeUniverse,JSON.parse('{"awT":{"bz":["C"],"bV":["C"],"bz.T":"C","bV.T":"C"},"aWx":{"bz":["eC"],"bV":["eC"],"bz.T":"eC","bV.T":"eC"},"Tb":{"j":[],"b":[]},"eh4":{"k":["Tb"]}}'))
var y=(function rtii(){var x=B.N
return{k:x("oE"),a:x("C"),r:x("kH"),m:x("fo"),E:x("eC"),b:x("JA?"),e:x("awT?"),d:x("O2?"),f:x("U3?"),w:x("aWx?")}})()};
(a=>{a["it9cO/tWpKZhHOBJpfWGg24FSz0="]=a.current})($__dart_deferred_initializers__);