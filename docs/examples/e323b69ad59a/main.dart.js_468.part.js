((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
l_(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.at(f,v,v,v,v,v,v,C.W):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.IU(l,r)
if(w==null)w=B.dr(l,r)}else w=g
return new A.MX(e,d,o,x,k,w,n,p,q,h,j,v,m)},
ajz:function ajz(d,e){this.a=d
this.b=e},
aEw:function aEw(d,e){this.a=d
this.b=e},
MX:function MX(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
dnc:function dnc(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.bZ$=d
_.aj$=e
_.c=_.a=null},
i9G:function i9G(){},
i9H:function i9H(){},
i9I:function i9I(){},
i9J:function i9J(){},
i9K:function i9K(){},
i9L:function i9L(){},
i9M:function i9M(){},
i9N:function i9N(){},
p3g(){var x=new Float64Array(4)
x[3]=1
return new A.a48(x)},
a48:function a48(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[270],A)
D=c[282]
E=c[298]
A.ajz.prototype={
kS(d){var x=B.Ia(this.a,this.b,d)
x.toString
return x}}
A.aEw.prototype={
kS(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.AL(new Float64Array(3)),a3=new B.AL(new Float64Array(3)),a4=A.p3g(),a5=A.p3g(),a6=new B.AL(new Float64Array(3)),a7=new B.AL(new Float64Array(3))
this.a.brI(a2,a4,a6)
this.b.brI(a3,a5,a7)
x=1-a8
w=a2.tN(x).ar(0,a3.tN(a8))
v=a4.tN(x).ar(0,a5.tN(a8))
u=new Float64Array(4)
t=new A.a48(u)
t.il(v)
t.nJ()
s=a6.tN(x).ar(0,a7.tN(a8))
x=new Float64Array(16)
v=new B.e6(x)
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
A.MX.prototype={
p(){return new A.dnc(null,null)}}
A.dnc.prototype={
nH(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.i9G()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.i9H()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.i9I()))
v.db=w.a(d.$3(v.db,v.a.z,new A.i9J()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.i9K()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.i9L()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.i9M()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.i9N()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gjS(),n=q.CW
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
return B.be(n,q.a.r,C.E,p,u,w,v,p,p,t,x,s,r,p)}}
A.a48.prototype={
il(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.eb(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bBA(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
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
nJ(){var x,w,v,u=Math.sqrt(this.ga6G())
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
ga6G(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gah(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
tN(d){var x=new Float64Array(4),w=new A.a48(x)
w.il(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bk(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gd9z(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.h.bk(g,a4)
x=C.h.bk(d,a1)
w=C.h.bk(e,a2)
v=C.h.bk(f,a3)
u=C.h.bk(g,a3)
t=C.h.bk(e,a1)
s=C.h.bk(f,a4)
r=C.h.bk(d,a2)
q=C.h.bk(g,a2)
p=C.h.bk(f,a1)
o=C.h.bk(d,a3)
n=C.h.bk(e,a4)
m=C.h.bk(g,a1)
l=C.h.bk(d,a4)
k=C.h.bk(e,a3)
j=C.h.bk(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.a48(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.a48){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga8(d){return B.da(this.a)},
ar(d,e){var x,w=new Float64Array(4),v=new A.a48(w)
v.il(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b3(d,e){var x,w=new Float64Array(4),v=new A.a48(w)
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
var z=a.updateTypes(["EK(@)","NE(@)","ajz(@)","aEw(@)"])
A.i9G.prototype={
$1(d){return new D.EK(y.k.a(d),null)},
$S:z+0}
A.i9H.prototype={
$1(d){return new E.NE(y.m.a(d),null)},
$S:z+1}
A.i9I.prototype={
$1(d){return new B.Iu(y.r.a(d),null)},
$S:415}
A.i9J.prototype={
$1(d){return new B.Iu(y.r.a(d),null)},
$S:415}
A.i9K.prototype={
$1(d){return new A.ajz(y.a.a(d),null)},
$S:z+2}
A.i9L.prototype={
$1(d){return new E.NE(y.m.a(d),null)},
$S:z+1}
A.i9M.prototype={
$1(d){return new A.aEw(y.E.a(d),null)},
$S:z+3}
A.i9N.prototype={
$1(d){return new D.EK(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bv,[A.ajz,A.aEw])
w(A.MX,B.vV)
w(A.dnc,B.vP)
x(B.d6,[A.i9G,A.i9H,A.i9I,A.i9J,A.i9K,A.i9L,A.i9M,A.i9N])
w(A.a48,B.a8)})()
B.cA(b.typeUniverse,JSON.parse('{"ajz":{"bv":["B"],"bQ":["B"],"bv.T":"B","bQ.T":"B"},"aEw":{"bv":["e6"],"bQ":["e6"],"bv.T":"e6","bQ.T":"e6"},"MX":{"k":[],"b":[]},"dnc":{"l":["MX"]}}'))
var y=(function rtii(){var x=B.M
return{k:x("n3"),a:x("B"),r:x("jY"),m:x("h9"),E:x("e6"),b:x("EK?"),e:x("ajz?"),d:x("Iu?"),f:x("NE?"),w:x("aEw?")}})()};
(a=>{a["Je9cnZwLh5m/Z6XV8yP0k6ranCE="]=a.current})($__dart_deferred_initializers__);