((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
l1(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.at(f,v,v,v,v,v,v,C.W):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.J4(l,r)
if(w==null)w=B.dr(l,r)}else w=g
return new A.Nj(e,d,o,x,k,w,n,p,q,h,j,v,m)},
akt:function akt(d,e){this.a=d
this.b=e},
aFx:function aFx(d,e){this.a=d
this.b=e},
Nj:function Nj(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
dp6:function dp6(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.bZ$=d
_.aj$=e
_.c=_.a=null},
idG:function idG(){},
idH:function idH(){},
idI:function idI(){},
idJ:function idJ(){},
idK:function idK(){},
idL:function idL(){},
idM:function idM(){},
idN:function idN(){},
pc8(){var x=new Float64Array(4)
x[3]=1
return new A.a4L(x)},
a4L:function a4L(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[275],A)
D=c[287]
E=c[302]
A.akt.prototype={
kW(d){var x=B.Ip(this.a,this.b,d)
x.toString
return x}}
A.aFx.prototype={
kW(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.AU(new Float64Array(3)),a3=new B.AU(new Float64Array(3)),a4=A.pc8(),a5=A.pc8(),a6=new B.AU(new Float64Array(3)),a7=new B.AU(new Float64Array(3))
this.a.bsY(a2,a4,a6)
this.b.bsY(a3,a5,a7)
x=1-a8
w=a2.tT(x).av(0,a3.tT(a8))
v=a4.tT(x).av(0,a5.tT(a8))
u=new Float64Array(4)
t=new A.a4L(u)
t.im(v)
t.nS()
s=a6.tT(x).av(0,a7.tT(a8))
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
A.Nj.prototype={
p(){return new A.dp6(null,null)}}
A.dp6.prototype={
nQ(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.idG()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.idH()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.idI()))
v.db=w.a(d.$3(v.db,v.a.z,new A.idJ()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.idK()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.idL()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.idM()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.idN()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gjV(),n=q.CW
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
return B.bd(n,q.a.r,C.E,p,u,w,v,p,p,t,x,s,r,p)}}
A.a4L.prototype={
im(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.eb(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bCR(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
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
nS(){var x,w,v,u=Math.sqrt(this.ga76())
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
ga76(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gaf(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
tT(d){var x=new Float64Array(4),w=new A.a4L(x)
w.im(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bj(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gdbR(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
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
return new A.a4L(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.a4L){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga8(d){return B.dc(this.a)},
av(d,e){var x,w=new Float64Array(4),v=new A.a4L(w)
v.im(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b3(d,e){var x,w=new Float64Array(4),v=new A.a4L(w)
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
return B.aJ(x[0])+", "+B.aJ(x[1])+", "+B.aJ(x[2])+" @ "+B.aJ(x[3])}}
var z=a.updateTypes(["EV(@)","O0(@)","akt(@)","aFx(@)"])
A.idG.prototype={
$1(d){return new D.EV(y.k.a(d),null)},
$S:z+0}
A.idH.prototype={
$1(d){return new E.O0(y.m.a(d),null)},
$S:z+1}
A.idI.prototype={
$1(d){return new B.IJ(y.r.a(d),null)},
$S:417}
A.idJ.prototype={
$1(d){return new B.IJ(y.r.a(d),null)},
$S:417}
A.idK.prototype={
$1(d){return new A.akt(y.a.a(d),null)},
$S:z+2}
A.idL.prototype={
$1(d){return new E.O0(y.m.a(d),null)},
$S:z+1}
A.idM.prototype={
$1(d){return new A.aFx(y.E.a(d),null)},
$S:z+3}
A.idN.prototype={
$1(d){return new D.EV(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bu,[A.akt,A.aFx])
w(A.Nj,B.w5)
w(A.dp6,B.w_)
x(B.d7,[A.idG,A.idH,A.idI,A.idJ,A.idK,A.idL,A.idM,A.idN])
w(A.a4L,B.a8)})()
B.cw(b.typeUniverse,JSON.parse('{"akt":{"bu":["B"],"bR":["B"],"bu.T":"B","bR.T":"B"},"aFx":{"bu":["e1"],"bR":["e1"],"bu.T":"e1","bR.T":"e1"},"Nj":{"k":[],"b":[]},"dp6":{"l":["Nj"]}}'))
var y=(function rtii(){var x=B.M
return{k:x("n8"),a:x("B"),r:x("k0"),m:x("fP"),E:x("e1"),b:x("EV?"),e:x("akt?"),d:x("IJ?"),f:x("O0?"),w:x("aFx?")}})()};
(a=>{a["EnT4QQJbjbziAjppGlFfXS98FRA="]=a.current})($__dart_deferred_initializers__);