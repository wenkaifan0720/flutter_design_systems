((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
kv(d,e,f,g,h,i,j,k,l,m,n,o,p,q){var x,w,v=null
if(i==null)x=f!=null?new B.ac(f,v,v,v,v,v,v,C.Q):v
else x=i
if(q!=null||l!=null){w=g==null?v:g.DM(l,q)
if(w==null)w=B.dh(l,q)}else w=g
return new A.KG(e,d,n,x,k,w,o,p,h,j,v,m)},
a3V:function a3V(d,e){this.a=d
this.b=e},
ajx:function ajx(d,e){this.a=d
this.b=e},
KG:function KG(d,e,f,g,h,i,j,k,l,m,n,o){var _=this
_.r=d
_.w=e
_.x=f
_.y=g
_.z=h
_.Q=i
_.at=j
_.ax=k
_.c=l
_.d=m
_.e=n
_.a=o},
csV:function csV(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.cc$=d
_.ao$=e
_.c=_.a=null},
fdi:function fdi(){},
fdj:function fdj(){},
fdk:function fdk(){},
fdl:function fdl(){},
fdm:function fdm(){},
fdn:function fdn(){},
fdo:function fdo(){},
fdp:function fdp(){},
kTa(){var x=new Float64Array(4)
x[3]=1
return new A.Ta(x)},
Ta:function Ta(d){this.a=d}},E
B=c[0]
C=c[2]
D=c[225]
A=a.updateHolder(c[184],A)
E=c[200]
A.a3V.prototype={
ja(d){var x=B.Di(this.a,this.b,d)
x.toString
return x}}
A.ajx.prototype={
ja(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.vv(new Float64Array(3)),a3=new B.vv(new Float64Array(3)),a4=A.kTa(),a5=A.kTa(),a6=new B.vv(new Float64Array(3)),a7=new B.vv(new Float64Array(3))
this.a.b1S(a2,a4,a6)
this.b.b1S(a3,a5,a7)
x=1-a8
w=a2.pr(x).aO(0,a3.pr(a8))
v=a4.pr(x).aO(0,a5.pr(a8))
u=new Float64Array(4)
t=new A.Ta(u)
t.j5(v)
t.mq()
s=a6.pr(x).aO(0,a7.pr(a8))
x=new Float64Array(16)
v=new B.eY(x)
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
v.t_(x[0],x[1],x[2],1)
return v}}
A.KG.prototype={
p(){return new A.csV(null,null)}}
A.csV.prototype={
lF(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.fdi()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.fdj()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.fdk()))
v.db=w.a(d.$3(v.db,v.a.z,new A.fdl()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.fdm()))
w=v.dy
v.a.toString
v.dy=x.a(d.$3(w,null,new A.fdn()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.fdo()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.fdp()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.giu(),n=q.CW
n=n==null?p:n.bj(o.gt())
x=q.cx
x=x==null?p:x.bj(o.gt())
w=q.cy
w=w==null?p:w.bj(o.gt())
v=q.db
v=v==null?p:v.bj(o.gt())
u=q.dx
u=u==null?p:u.bj(o.gt())
t=q.dy
t=t==null?p:t.bj(o.gt())
s=q.fr
s=s==null?p:s.bj(o.gt())
r=q.fx
r=r==null?p:r.bj(o.gt())
return B.b1(n,q.a.r,C.A,p,u,w,v,p,p,t,x,s,r,p)}}
A.Ta.prototype={
j5(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.e1(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
ba0(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.e1(r)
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
t.$flags&2&&B.e1(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
mq(){var x,w,v,u=Math.sqrt(this.gYh())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.e1(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gYh(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gah(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
pr(d){var x=new Float64Array(4),w=new A.Ta(x)
w.j5(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bm(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcpG(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.bm(g,a4)
x=C.i.bm(d,a1)
w=C.i.bm(e,a2)
v=C.i.bm(f,a3)
u=C.i.bm(g,a3)
t=C.i.bm(e,a1)
s=C.i.bm(f,a4)
r=C.i.bm(d,a2)
q=C.i.bm(g,a2)
p=C.i.bm(f,a1)
o=C.i.bm(d,a3)
n=C.i.bm(e,a4)
m=C.i.bm(g,a1)
l=C.i.bm(d,a4)
k=C.i.bm(e,a3)
j=C.i.bm(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.Ta(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.Ta){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga3(d){return B.cC(this.a)},
aO(d,e){var x,w=new Float64Array(4),v=new A.Ta(w)
v.j5(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b3(d,e){var x,w=new Float64Array(4),v=new A.Ta(w)
v.j5(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
u(d,e){return this.a[e]},
Z(d,e,f){var x=this.a
x.$flags&2&&B.e1(x)
x[e]=f},
I(d){var x=this.a
return B.ay(x[0])+", "+B.ay(x[1])+", "+B.ay(x[2])+" @ "+B.ay(x[3])}}
var z=a.updateTypes(["yO(@)","FE(@)","a3V(@)","ajx(@)"])
A.fdi.prototype={
$1(d){return new E.yO(y.k.a(d),null)},
$S:z+0}
A.fdj.prototype={
$1(d){return new D.FE(y.m.a(d),null)},
$S:z+1}
A.fdk.prototype={
$1(d){return new B.BR(y.r.a(d),null)},
$S:325}
A.fdl.prototype={
$1(d){return new B.BR(y.r.a(d),null)},
$S:325}
A.fdm.prototype={
$1(d){return new A.a3V(y.a.a(d),null)},
$S:z+2}
A.fdn.prototype={
$1(d){return new D.FE(y.m.a(d),null)},
$S:z+1}
A.fdo.prototype={
$1(d){return new A.ajx(y.E.a(d),null)},
$S:z+3}
A.fdp.prototype={
$1(d){return new E.yO(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.be,[A.a3V,A.ajx])
w(A.KG,B.qm)
w(A.csV,B.qc)
x(B.cS,[A.fdi,A.fdj,A.fdk,A.fdl,A.fdm,A.fdn,A.fdo,A.fdp])
w(A.Ta,B.a0)})()
B.ck(b.typeUniverse,JSON.parse('{"a3V":{"be":["E"],"bq":["E"],"bq.T":"E","be.T":"E"},"ajx":{"be":["eY"],"bq":["eY"],"bq.T":"eY","be.T":"eY"},"KG":{"k":[],"b":[]},"csV":{"l":["KG"]}}'))
var y=(function rtii(){var x=B.K
return{k:x("kY"),a:x("E"),r:x("io"),m:x("fd"),E:x("eY"),b:x("yO?"),e:x("a3V?"),d:x("BR?"),f:x("FE?"),w:x("ajx?")}})()};
(a=>{a["9CZCh89OBeLpvZzEnRUsR3BvCRk="]=a.current})($__dart_deferred_initializers__);