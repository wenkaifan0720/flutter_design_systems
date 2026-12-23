((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
l0(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.at(f,v,v,v,v,v,v,C.V):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.J_(l,r)
if(w==null)w=B.dr(l,r)}else w=g
return new A.Ne(e,d,o,x,k,w,n,p,q,h,j,v,m)},
akj:function akj(d,e){this.a=d
this.b=e},
aFp:function aFp(d,e){this.a=d
this.b=e},
Ne:function Ne(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
doS:function doS(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.bZ$=d
_.aj$=e
_.c=_.a=null},
ibY:function ibY(){},
ibZ:function ibZ(){},
ic_:function ic_(){},
ic0:function ic0(){},
ic1:function ic1(){},
ic2:function ic2(){},
ic3:function ic3(){},
ic4:function ic4(){},
pa8(){var x=new Float64Array(4)
x[3]=1
return new A.a4G(x)},
a4G:function a4G(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[275],A)
D=c[287]
E=c[302]
A.akj.prototype={
kV(d){var x=B.Im(this.a,this.b,d)
x.toString
return x}}
A.aFp.prototype={
kV(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.AR(new Float64Array(3)),a3=new B.AR(new Float64Array(3)),a4=A.pa8(),a5=A.pa8(),a6=new B.AR(new Float64Array(3)),a7=new B.AR(new Float64Array(3))
this.a.bsq(a2,a4,a6)
this.b.bsq(a3,a5,a7)
x=1-a8
w=a2.tR(x).av(0,a3.tR(a8))
v=a4.tR(x).av(0,a5.tR(a8))
u=new Float64Array(4)
t=new A.a4G(u)
t.im(v)
t.nR()
s=a6.tR(x).av(0,a7.tR(a8))
x=new Float64Array(16)
v=new B.e1(x)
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
v.oB(x[0],x[1],x[2],1)
return v}}
A.Ne.prototype={
p(){return new A.doS(null,null)}}
A.doS.prototype={
nP(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.ibY()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.ibZ()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.ic_()))
v.db=w.a(d.$3(v.db,v.a.z,new A.ic0()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.ic1()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.ic2()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.ic3()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.ic4()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gjV(),n=q.CW
n=n==null?p:n.bx(o.gt())
x=q.cx
x=x==null?p:x.bx(o.gt())
w=q.cy
w=w==null?p:w.bx(o.gt())
v=q.db
v=v==null?p:v.bx(o.gt())
u=q.dx
u=u==null?p:u.bx(o.gt())
t=q.dy
t=t==null?p:t.bx(o.gt())
s=q.fr
s=s==null?p:s.bx(o.gt())
r=q.fx
r=r==null?p:r.bx(o.gt())
return B.bd(n,q.a.r,C.E,p,u,w,v,p,p,t,x,s,r,p)}}
A.a4G.prototype={
im(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.eb(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bCk(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.eb(r)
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
t.$flags&2&&B.eb(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
nR(){var x,w,v,u=Math.sqrt(this.ga6M())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.eb(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
ga6M(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gaf(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
tR(d){var x=new Float64Array(4),w=new A.a4G(x)
w.im(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bi(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gdb_(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.h.bi(g,a4)
x=C.h.bi(d,a1)
w=C.h.bi(e,a2)
v=C.h.bi(f,a3)
u=C.h.bi(g,a3)
t=C.h.bi(e,a1)
s=C.h.bi(f,a4)
r=C.h.bi(d,a2)
q=C.h.bi(g,a2)
p=C.h.bi(f,a1)
o=C.h.bi(d,a3)
n=C.h.bi(e,a4)
m=C.h.bi(g,a1)
l=C.h.bi(d,a4)
k=C.h.bi(e,a3)
j=C.h.bi(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.a4G(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.a4G){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga8(d){return B.dc(this.a)},
av(d,e){var x,w=new Float64Array(4),v=new A.a4G(w)
v.im(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b3(d,e){var x,w=new Float64Array(4),v=new A.a4G(w)
v.im(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
u(d,e){return this.a[e]},
a2(d,e,f){var x=this.a
x.$flags&2&&B.eb(x)
x[e]=f},
N(d){var x=this.a
return B.aH(x[0])+", "+B.aH(x[1])+", "+B.aH(x[2])+" @ "+B.aH(x[3])}}
var z=a.updateTypes(["EV(@)","NV(@)","akj(@)","aFp(@)"])
A.ibY.prototype={
$1(d){return new D.EV(y.k.a(d),null)},
$S:z+0}
A.ibZ.prototype={
$1(d){return new E.NV(y.m.a(d),null)},
$S:z+1}
A.ic_.prototype={
$1(d){return new B.IG(y.r.a(d),null)},
$S:366}
A.ic0.prototype={
$1(d){return new B.IG(y.r.a(d),null)},
$S:366}
A.ic1.prototype={
$1(d){return new A.akj(y.a.a(d),null)},
$S:z+2}
A.ic2.prototype={
$1(d){return new E.NV(y.m.a(d),null)},
$S:z+1}
A.ic3.prototype={
$1(d){return new A.aFp(y.E.a(d),null)},
$S:z+3}
A.ic4.prototype={
$1(d){return new D.EV(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bv,[A.akj,A.aFp])
w(A.Ne,B.w4)
w(A.doS,B.vZ)
x(B.d7,[A.ibY,A.ibZ,A.ic_,A.ic0,A.ic1,A.ic2,A.ic3,A.ic4])
w(A.a4G,B.a8)})()
B.cw(b.typeUniverse,JSON.parse('{"akj":{"bv":["A"],"bR":["A"],"bv.T":"A","bR.T":"A"},"aFp":{"bv":["e1"],"bR":["e1"],"bv.T":"e1","bR.T":"e1"},"Ne":{"k":[],"b":[]},"doS":{"l":["Ne"]}}'))
var y=(function rtii(){var x=B.M
return{k:x("n7"),a:x("A"),r:x("k0"),m:x("fN"),E:x("e1"),b:x("EV?"),e:x("akj?"),d:x("IG?"),f:x("NV?"),w:x("aFp?")}})()};
(a=>{a["D7jVTZ/6owHEI88Qpkz+vQGo300="]=a.current})($__dart_deferred_initializers__);