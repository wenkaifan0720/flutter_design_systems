((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
l_(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.at(f,v,v,v,v,v,v,C.V):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.IV(l,r)
if(w==null)w=B.dr(l,r)}else w=g
return new A.N3(e,d,o,x,k,w,n,p,q,h,j,v,m)},
ajH:function ajH(d,e){this.a=d
this.b=e},
aEK:function aEK(d,e){this.a=d
this.b=e},
N3:function N3(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
dnt:function dnt(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.bZ$=d
_.aj$=e
_.c=_.a=null},
ia6:function ia6(){},
ia7:function ia7(){},
ia8:function ia8(){},
ia9:function ia9(){},
iaa:function iaa(){},
iab:function iab(){},
iac:function iac(){},
iad:function iad(){},
p4o(){var x=new Float64Array(4)
x[3]=1
return new A.a4f(x)},
a4f:function a4f(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[275],A)
D=c[287]
E=c[302]
A.ajH.prototype={
kS(d){var x=B.Ig(this.a,this.b,d)
x.toString
return x}}
A.aEK.prototype={
kS(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.AN(new Float64Array(3)),a3=new B.AN(new Float64Array(3)),a4=A.p4o(),a5=A.p4o(),a6=new B.AN(new Float64Array(3)),a7=new B.AN(new Float64Array(3))
this.a.brJ(a2,a4,a6)
this.b.brJ(a3,a5,a7)
x=1-a8
w=a2.tO(x).au(0,a3.tO(a8))
v=a4.tO(x).au(0,a5.tO(a8))
u=new Float64Array(4)
t=new A.a4f(u)
t.il(v)
t.nK()
s=a6.tO(x).au(0,a7.tO(a8))
x=new Float64Array(16)
v=new B.e5(x)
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
v.oy(x[0],x[1],x[2],1)
return v}}
A.N3.prototype={
p(){return new A.dnt(null,null)}}
A.dnt.prototype={
nI(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.ia6()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.ia7()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.ia8()))
v.db=w.a(d.$3(v.db,v.a.z,new A.ia9()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.iaa()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.iab()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.iac()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.iad()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gjS(),n=q.CW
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
return B.be(n,q.a.r,C.E,p,u,w,v,p,p,t,x,s,r,p)}}
A.a4f.prototype={
il(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.eb(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bBB(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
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
nK(){var x,w,v,u=Math.sqrt(this.ga6I())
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
ga6I(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gah(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
tO(d){var x=new Float64Array(4),w=new A.a4f(x)
w.il(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bl(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gd9I(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.h.bl(g,a4)
x=C.h.bl(d,a1)
w=C.h.bl(e,a2)
v=C.h.bl(f,a3)
u=C.h.bl(g,a3)
t=C.h.bl(e,a1)
s=C.h.bl(f,a4)
r=C.h.bl(d,a2)
q=C.h.bl(g,a2)
p=C.h.bl(f,a1)
o=C.h.bl(d,a3)
n=C.h.bl(e,a4)
m=C.h.bl(g,a1)
l=C.h.bl(d,a4)
k=C.h.bl(e,a3)
j=C.h.bl(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.a4f(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.a4f){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga8(d){return B.da(this.a)},
au(d,e){var x,w=new Float64Array(4),v=new A.a4f(w)
v.il(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b3(d,e){var x,w=new Float64Array(4),v=new A.a4f(w)
v.il(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
u(d,e){return this.a[e]},
a3(d,e,f){var x=this.a
x.$flags&2&&B.eb(x)
x[e]=f},
N(d){var x=this.a
return B.aH(x[0])+", "+B.aH(x[1])+", "+B.aH(x[2])+" @ "+B.aH(x[3])}}
var z=a.updateTypes(["EP(@)","NK(@)","ajH(@)","aEK(@)"])
A.ia6.prototype={
$1(d){return new D.EP(y.k.a(d),null)},
$S:z+0}
A.ia7.prototype={
$1(d){return new E.NK(y.m.a(d),null)},
$S:z+1}
A.ia8.prototype={
$1(d){return new B.IA(y.r.a(d),null)},
$S:419}
A.ia9.prototype={
$1(d){return new B.IA(y.r.a(d),null)},
$S:419}
A.iaa.prototype={
$1(d){return new A.ajH(y.a.a(d),null)},
$S:z+2}
A.iab.prototype={
$1(d){return new E.NK(y.m.a(d),null)},
$S:z+1}
A.iac.prototype={
$1(d){return new A.aEK(y.E.a(d),null)},
$S:z+3}
A.iad.prototype={
$1(d){return new D.EP(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bv,[A.ajH,A.aEK])
w(A.N3,B.vW)
w(A.dnt,B.vQ)
x(B.d6,[A.ia6,A.ia7,A.ia8,A.ia9,A.iaa,A.iab,A.iac,A.iad])
w(A.a4f,B.a8)})()
B.cw(b.typeUniverse,JSON.parse('{"ajH":{"bv":["B"],"bR":["B"],"bv.T":"B","bR.T":"B"},"aEK":{"bv":["e5"],"bR":["e5"],"bv.T":"e5","bR.T":"e5"},"N3":{"k":[],"b":[]},"dnt":{"l":["N3"]}}'))
var y=(function rtii(){var x=B.M
return{k:x("n2"),a:x("B"),r:x("jZ"),m:x("fK"),E:x("e5"),b:x("EP?"),e:x("ajH?"),d:x("IA?"),f:x("NK?"),w:x("aEK?")}})()};
(a=>{a["SYS8scBISOlsaKYuMO41YCiitrY="]=a.current})($__dart_deferred_initializers__);