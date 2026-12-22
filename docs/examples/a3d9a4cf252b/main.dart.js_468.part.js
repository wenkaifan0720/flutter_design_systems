((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
l_(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.at(f,v,v,v,v,v,v,C.W):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.IU(l,r)
if(w==null)w=B.dr(l,r)}else w=g
return new A.MW(e,d,o,x,k,w,n,p,q,h,j,v,m)},
ajw:function ajw(d,e){this.a=d
this.b=e},
aEu:function aEu(d,e){this.a=d
this.b=e},
MW:function MW(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
dn7:function dn7(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.bZ$=d
_.aj$=e
_.c=_.a=null},
i9s:function i9s(){},
i9t:function i9t(){},
i9u:function i9u(){},
i9v:function i9v(){},
i9w:function i9w(){},
i9x:function i9x(){},
i9y:function i9y(){},
i9z:function i9z(){},
p2Q(){var x=new Float64Array(4)
x[3]=1
return new A.a47(x)},
a47:function a47(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[271],A)
D=c[282]
E=c[298]
A.ajw.prototype={
kS(d){var x=B.Ia(this.a,this.b,d)
x.toString
return x}}
A.aEu.prototype={
kS(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.AL(new Float64Array(3)),a3=new B.AL(new Float64Array(3)),a4=A.p2Q(),a5=A.p2Q(),a6=new B.AL(new Float64Array(3)),a7=new B.AL(new Float64Array(3))
this.a.brA(a2,a4,a6)
this.b.brA(a3,a5,a7)
x=1-a8
w=a2.tN(x).ar(0,a3.tN(a8))
v=a4.tN(x).ar(0,a5.tN(a8))
u=new Float64Array(4)
t=new A.a47(u)
t.ik(v)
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
v.ox(x[0],x[1],x[2],1)
return v}}
A.MW.prototype={
p(){return new A.dn7(null,null)}}
A.dn7.prototype={
nH(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.i9s()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.i9t()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.i9u()))
v.db=w.a(d.$3(v.db,v.a.z,new A.i9v()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.i9w()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.i9x()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.i9y()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.i9z()))},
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
A.a47.prototype={
ik(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.eb(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bBq(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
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
tN(d){var x=new Float64Array(4),w=new A.a47(x)
w.ik(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bk(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gd9o(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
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
return new A.a47(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.a47){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga8(d){return B.da(this.a)},
ar(d,e){var x,w=new Float64Array(4),v=new A.a47(w)
v.ik(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b3(d,e){var x,w=new Float64Array(4),v=new A.a47(w)
v.ik(this)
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
var z=a.updateTypes(["EK(@)","ND(@)","ajw(@)","aEu(@)"])
A.i9s.prototype={
$1(d){return new D.EK(y.k.a(d),null)},
$S:z+0}
A.i9t.prototype={
$1(d){return new E.ND(y.m.a(d),null)},
$S:z+1}
A.i9u.prototype={
$1(d){return new B.Iu(y.r.a(d),null)},
$S:413}
A.i9v.prototype={
$1(d){return new B.Iu(y.r.a(d),null)},
$S:413}
A.i9w.prototype={
$1(d){return new A.ajw(y.a.a(d),null)},
$S:z+2}
A.i9x.prototype={
$1(d){return new E.ND(y.m.a(d),null)},
$S:z+1}
A.i9y.prototype={
$1(d){return new A.aEu(y.E.a(d),null)},
$S:z+3}
A.i9z.prototype={
$1(d){return new D.EK(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bu,[A.ajw,A.aEu])
w(A.MW,B.vV)
w(A.dn7,B.vP)
x(B.d6,[A.i9s,A.i9t,A.i9u,A.i9v,A.i9w,A.i9x,A.i9y,A.i9z])
w(A.a47,B.a8)})()
B.cA(b.typeUniverse,JSON.parse('{"ajw":{"bu":["B"],"bP":["B"],"bu.T":"B","bP.T":"B"},"aEu":{"bu":["e6"],"bP":["e6"],"bu.T":"e6","bP.T":"e6"},"MW":{"k":[],"b":[]},"dn7":{"l":["MW"]}}'))
var y=(function rtii(){var x=B.M
return{k:x("n3"),a:x("B"),r:x("jY"),m:x("h9"),E:x("e6"),b:x("EK?"),e:x("ajw?"),d:x("Iu?"),f:x("ND?"),w:x("aEu?")}})()};
(a=>{a["TmobcnuuDMO9Fbr8wwk8KH+pEmY="]=a.current})($__dart_deferred_initializers__);