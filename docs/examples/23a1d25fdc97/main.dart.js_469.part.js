((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
l4(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.av(f,v,v,v,v,v,v,C.X):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.JO(l,r)
if(w==null)w=B.dv(l,r)}else w=g
return new A.NO(e,d,o,x,k,w,n,p,q,h,j,v,m)},
alS:function alS(d,e){this.a=d
this.b=e},
aGY:function aGY(d,e){this.a=d
this.b=e},
NO:function NO(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
dsK:function dsK(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.c0$=d
_.ak$=e
_.c=_.a=null},
imr:function imr(){},
ims:function ims(){},
imt:function imt(){},
imu:function imu(){},
imv:function imv(){},
imw:function imw(){},
imx:function imx(){},
imy:function imy(){},
pq_(){var x=new Float64Array(4)
x[3]=1
return new A.a5J(x)},
a5J:function a5J(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[284],A)
D=c[296]
E=c[311]
A.alS.prototype={
l4(d){var x=B.IT(this.a,this.b,d)
x.toString
return x}}
A.aGY.prototype={
l4(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.B8(new Float64Array(3)),a3=new B.B8(new Float64Array(3)),a4=A.pq_(),a5=A.pq_(),a6=new B.B8(new Float64Array(3)),a7=new B.B8(new Float64Array(3))
this.a.by4(a2,a4,a6)
this.b.by4(a3,a5,a7)
x=1-a8
w=a2.ua(x).av(0,a3.ua(a8))
v=a4.ua(x).av(0,a5.ua(a8))
u=new Float64Array(4)
t=new A.a5J(u)
t.it(v)
t.o5()
s=a6.ua(x).av(0,a7.ua(a8))
x=new Float64Array(16)
v=new B.e3(x)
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
v.nl(x[0],x[1],x[2],1)
return v}}
A.NO.prototype={
p(){return new A.dsK(null,null)}}
A.dsK.prototype={
o2(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.imr()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.ims()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.imt()))
v.db=w.a(d.$3(v.db,v.a.z,new A.imu()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.imv()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.imw()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.imx()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.imy()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gk0(),n=q.CW
n=n==null?p:n.by(o.gt())
x=q.cx
x=x==null?p:x.by(o.gt())
w=q.cy
w=w==null?p:w.by(o.gt())
v=q.db
v=v==null?p:v.by(o.gt())
u=q.dx
u=u==null?p:u.by(o.gt())
t=q.dy
t=t==null?p:t.by(o.gt())
s=q.fr
s=s==null?p:s.by(o.gt())
r=q.fx
r=r==null?p:r.by(o.gt())
return B.bc(n,q.a.r,C.D,p,u,w,v,p,p,t,x,s,r,p)}}
A.a5J.prototype={
it(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.e8(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bI3(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.e8(r)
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
t.$flags&2&&B.e8(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
o5(){var x,w,v,u=Math.sqrt(this.ga8S())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.e8(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
ga8S(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gag(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
ua(d){var x=new Float64Array(4),w=new A.a5J(x)
w.it(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bj(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gdk8(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.h.bj(g,a4)
x=C.h.bj(d,a1)
w=C.h.bj(e,a2)
v=C.h.bj(f,a3)
u=C.h.bj(g,a3)
t=C.h.bj(e,a1)
s=C.h.bj(f,a4)
r=C.h.bj(d,a2)
q=C.h.bj(g,a2)
p=C.h.bj(f,a1)
o=C.h.bj(d,a3)
n=C.h.bj(e,a4)
m=C.h.bj(g,a1)
l=C.h.bj(d,a4)
k=C.h.bj(e,a3)
j=C.h.bj(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.a5J(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.a5J){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga8(d){return B.de(this.a)},
av(d,e){var x,w=new Float64Array(4),v=new A.a5J(w)
v.it(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b6(d,e){var x,w=new Float64Array(4),v=new A.a5J(w)
v.it(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
u(d,e){return this.a[e]},
a_(d,e,f){var x=this.a
x.$flags&2&&B.e8(x)
x[e]=f},
O(d){var x=this.a
return B.aK(x[0])+", "+B.aK(x[1])+", "+B.aK(x[2])+" @ "+B.aK(x[3])}}
var z=a.updateTypes(["Fi(@)","Ox(@)","alS(@)","aGY(@)"])
A.imr.prototype={
$1(d){return new D.Fi(y.k.a(d),null)},
$S:z+0}
A.ims.prototype={
$1(d){return new E.Ox(y.m.a(d),null)},
$S:z+1}
A.imt.prototype={
$1(d){return new B.Jb(y.r.a(d),null)},
$S:374}
A.imu.prototype={
$1(d){return new B.Jb(y.r.a(d),null)},
$S:374}
A.imv.prototype={
$1(d){return new A.alS(y.a.a(d),null)},
$S:z+2}
A.imw.prototype={
$1(d){return new E.Ox(y.m.a(d),null)},
$S:z+1}
A.imx.prototype={
$1(d){return new A.aGY(y.E.a(d),null)},
$S:z+3}
A.imy.prototype={
$1(d){return new D.Fi(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.by,[A.alS,A.aGY])
w(A.NO,B.wm)
w(A.dsK,B.wd)
x(B.d5,[A.imr,A.ims,A.imt,A.imu,A.imv,A.imw,A.imx,A.imy])
w(A.a5J,B.a8)})()
B.cv(b.typeUniverse,JSON.parse('{"alS":{"by":["C"],"bT":["C"],"by.T":"C","bT.T":"C"},"aGY":{"by":["e3"],"bT":["e3"],"by.T":"e3","bT.T":"e3"},"NO":{"k":[],"b":[]},"dsK":{"l":["NO"]}}'))
var y=(function rtii(){var x=B.M
return{k:x("ni"),a:x("C"),r:x("k7"),m:x("fS"),E:x("e3"),b:x("Fi?"),e:x("alS?"),d:x("Jb?"),f:x("Ox?"),w:x("aGY?")}})()};
(a=>{a["4WJjeQn175ALMZzjA1bhsptiMzs="]=a.current})($__dart_deferred_initializers__);