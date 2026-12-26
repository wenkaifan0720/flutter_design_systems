((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
lc(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.av(f,v,v,v,v,v,v,C.X):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.Kv(l,r)
if(w==null)w=B.du(l,r)}else w=g
return new A.Oo(e,d,o,x,k,w,n,p,q,h,j,v,m)},
amC:function amC(d,e){this.a=d
this.b=e},
aHN:function aHN(d,e){this.a=d
this.b=e},
Oo:function Oo(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
duD:function duD(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.c1$=d
_.ak$=e
_.c=_.a=null},
ipx:function ipx(){},
ipy:function ipy(){},
ipz:function ipz(){},
ipA:function ipA(){},
ipB:function ipB(){},
ipC:function ipC(){},
ipD:function ipD(){},
ipE:function ipE(){},
pwX(){var x=new Float64Array(4)
x[3]=1
return new A.a6k(x)},
a6k:function a6k(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[287],A)
D=c[299]
E=c[314]
A.amC.prototype={
l7(d){var x=B.Ji(this.a,this.b,d)
x.toString
return x}}
A.aHN.prototype={
l7(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.Bt(new Float64Array(3)),a3=new B.Bt(new Float64Array(3)),a4=A.pwX(),a5=A.pwX(),a6=new B.Bt(new Float64Array(3)),a7=new B.Bt(new Float64Array(3))
this.a.bA3(a2,a4,a6)
this.b.bA3(a3,a5,a7)
x=1-a8
w=a2.ul(x).ar(0,a3.ul(a8))
v=a4.ul(x).ar(0,a5.ul(a8))
u=new Float64Array(4)
t=new A.a6k(u)
t.iv(v)
t.oa()
s=a6.ul(x).ar(0,a7.ul(a8))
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
v.nr(x[0],x[1],x[2],1)
return v}}
A.Oo.prototype={
p(){return new A.duD(null,null)}}
A.duD.prototype={
o7(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.ipx()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.ipy()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.ipz()))
v.db=w.a(d.$3(v.db,v.a.z,new A.ipA()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.ipB()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.ipC()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.ipD()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.ipE()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gk7(),n=q.CW
n=n==null?p:n.bA(o.gt())
x=q.cx
x=x==null?p:x.bA(o.gt())
w=q.cy
w=w==null?p:w.bA(o.gt())
v=q.db
v=v==null?p:v.bA(o.gt())
u=q.dx
u=u==null?p:u.bA(o.gt())
t=q.dy
t=t==null?p:t.bA(o.gt())
s=q.fr
s=s==null?p:s.bA(o.gt())
r=q.fx
r=r==null?p:r.bA(o.gt())
return B.bc(n,q.a.r,C.E,p,u,w,v,p,p,t,x,s,r,p)}}
A.a6k.prototype={
iv(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.ec(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bK4(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.ec(r)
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
t.$flags&2&&B.ec(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
oa(){var x,w,v,u=Math.sqrt(this.gaa2())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.ec(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gaa2(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gaf(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
ul(d){var x=new Float64Array(4),w=new A.a6k(x)
w.iv(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bm(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gdnJ(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.h.bm(g,a4)
x=C.h.bm(d,a1)
w=C.h.bm(e,a2)
v=C.h.bm(f,a3)
u=C.h.bm(g,a3)
t=C.h.bm(e,a1)
s=C.h.bm(f,a4)
r=C.h.bm(d,a2)
q=C.h.bm(g,a2)
p=C.h.bm(f,a1)
o=C.h.bm(d,a3)
n=C.h.bm(e,a4)
m=C.h.bm(g,a1)
l=C.h.bm(d,a4)
k=C.h.bm(e,a3)
j=C.h.bm(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.a6k(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.a6k){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga9(d){return B.de(this.a)},
ar(d,e){var x,w=new Float64Array(4),v=new A.a6k(w)
v.iv(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b6(d,e){var x,w=new Float64Array(4),v=new A.a6k(w)
v.iv(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
u(d,e){return this.a[e]},
a_(d,e,f){var x=this.a
x.$flags&2&&B.ec(x)
x[e]=f},
O(d){var x=this.a
return B.aK(x[0])+", "+B.aK(x[1])+", "+B.aK(x[2])+" @ "+B.aK(x[3])}}
var z=a.updateTypes(["FD(@)","P9(@)","amC(@)","aHN(@)"])
A.ipx.prototype={
$1(d){return new D.FD(y.k.a(d),null)},
$S:z+0}
A.ipy.prototype={
$1(d){return new E.P9(y.m.a(d),null)},
$S:z+1}
A.ipz.prototype={
$1(d){return new B.JB(y.r.a(d),null)},
$S:433}
A.ipA.prototype={
$1(d){return new B.JB(y.r.a(d),null)},
$S:433}
A.ipB.prototype={
$1(d){return new A.amC(y.a.a(d),null)},
$S:z+2}
A.ipC.prototype={
$1(d){return new E.P9(y.m.a(d),null)},
$S:z+1}
A.ipD.prototype={
$1(d){return new A.aHN(y.E.a(d),null)},
$S:z+3}
A.ipE.prototype={
$1(d){return new D.FD(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.by,[A.amC,A.aHN])
w(A.Oo,B.wA)
w(A.duD,B.wr)
x(B.d6,[A.ipx,A.ipy,A.ipz,A.ipA,A.ipB,A.ipC,A.ipD,A.ipE])
w(A.a6k,B.a8)})()
B.cs(b.typeUniverse,JSON.parse('{"amC":{"by":["B"],"bU":["B"],"by.T":"B","bU.T":"B"},"aHN":{"by":["e6"],"bU":["e6"],"by.T":"e6","bU.T":"e6"},"Oo":{"k":[],"b":[]},"duD":{"l":["Oo"]}}'))
var y=(function rtii(){var x=B.M
return{k:x("nr"),a:x("B"),r:x("kc"),m:x("fx"),E:x("e6"),b:x("FD?"),e:x("amC?"),d:x("JB?"),f:x("P9?"),w:x("aHN?")}})()};
(a=>{a["vH2MhWCacIMCo2Iairo9D8+jlkE="]=a.current})($__dart_deferred_initializers__);