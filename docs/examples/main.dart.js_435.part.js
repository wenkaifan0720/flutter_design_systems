((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
l0(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.am(f,v,v,v,v,v,v,C.V):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.Hm(l,r)
if(w==null)w=B.dp(l,r)}else w=g
return new A.S3(e,d,o,x,k,w,n,p,q,h,j,v,m)},
aft:function aft(d,e){this.a=d
this.b=e},
azz:function azz(d,e){this.a=d
this.b=e},
S3:function S3(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
daR:function daR(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.c5$=d
_.ak$=e
_.c=_.a=null},
hO6:function hO6(){},
hO7:function hO7(){},
hO8:function hO8(){},
hO9:function hO9(){},
hOa:function hOa(){},
hOb:function hOb(){},
hOc:function hOc(){},
hOd:function hOd(){},
o5Y(){var x=new Float64Array(4)
x[3]=1
return new A.a0X(x)},
a0X:function a0X(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[250],A)
D=c[263]
E=c[274]
A.aft.prototype={
ku(d){var x=B.Gu(this.a,this.b,d)
x.toString
return x}}
A.azz.prototype={
ku(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.zt(new Float64Array(3)),a3=new B.zt(new Float64Array(3)),a4=A.o5Y(),a5=A.o5Y(),a6=new B.zt(new Float64Array(3)),a7=new B.zt(new Float64Array(3))
this.a.bhh(a2,a4,a6)
this.b.bhh(a3,a5,a7)
x=1-a8
w=a2.rR(x).aw(0,a3.rR(a8))
v=a4.rR(x).aw(0,a5.rR(a8))
u=new Float64Array(4)
t=new A.a0X(u)
t.i_(v)
t.n9()
s=a6.rR(x).aw(0,a7.rR(a8))
x=new Float64Array(16)
v=new B.e9(x)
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
v.os(x[0],x[1],x[2],1)
return v}}
A.S3.prototype={
p(){return new A.daR(null,null)}}
A.daR.prototype={
n7(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.hO6()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.hO7()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.hO8()))
v.db=w.a(d.$3(v.db,v.a.z,new A.hO9()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.hOa()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.hOb()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.hOc()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.hOd()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gjv(),n=q.CW
n=n==null?p:n.bw(o.gt())
x=q.cx
x=x==null?p:x.bw(o.gt())
w=q.cy
w=w==null?p:w.bw(o.gt())
v=q.db
v=v==null?p:v.bw(o.gt())
u=q.dx
u=u==null?p:u.bw(o.gt())
t=q.dy
t=t==null?p:t.bw(o.gt())
s=q.fr
s=s==null?p:s.bw(o.gt())
r=q.fx
r=r==null?p:r.bw(o.gt())
return B.b3(n,q.a.r,C.D,p,u,w,v,p,p,t,x,s,r,p)}}
A.a0X.prototype={
i_(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.ec(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bqu(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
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
n9(){var x,w,v,u=Math.sqrt(this.ga3b())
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
ga3b(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gag(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
rR(d){var x=new Float64Array(4),w=new A.a0X(x)
w.i_(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bp(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcSZ(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.bp(g,a4)
x=C.i.bp(d,a1)
w=C.i.bp(e,a2)
v=C.i.bp(f,a3)
u=C.i.bp(g,a3)
t=C.i.bp(e,a1)
s=C.i.bp(f,a4)
r=C.i.bp(d,a2)
q=C.i.bp(g,a2)
p=C.i.bp(f,a1)
o=C.i.bp(d,a3)
n=C.i.bp(e,a4)
m=C.i.bp(g,a1)
l=C.i.bp(d,a4)
k=C.i.bp(e,a3)
j=C.i.bp(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.a0X(i)},
j(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.a0X){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga7(d){return B.d5(this.a)},
aw(d,e){var x,w=new Float64Array(4),v=new A.a0X(w)
v.i_(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
ba(d,e){var x,w=new Float64Array(4),v=new A.a0X(w)
v.i_(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
v(d,e){return this.a[e]},
a1(d,e,f){var x=this.a
x.$flags&2&&B.ec(x)
x[e]=f},
N(d){var x=this.a
return B.aD(x[0])+", "+B.aD(x[1])+", "+B.aD(x[2])+" @ "+B.aD(x[3])}}
var z=a.updateTypes(["Dl(@)","LI(@)","aft(@)","azz(@)"])
A.hO6.prototype={
$1(d){return new D.Dl(y.k.a(d),null)},
$S:z+0}
A.hO7.prototype={
$1(d){return new E.LI(y.m.a(d),null)},
$S:z+1}
A.hO8.prototype={
$1(d){return new B.GO(y.r.a(d),null)},
$S:394}
A.hO9.prototype={
$1(d){return new B.GO(y.r.a(d),null)},
$S:394}
A.hOa.prototype={
$1(d){return new A.aft(y.a.a(d),null)},
$S:z+2}
A.hOb.prototype={
$1(d){return new E.LI(y.m.a(d),null)},
$S:z+1}
A.hOc.prototype={
$1(d){return new A.azz(y.E.a(d),null)},
$S:z+3}
A.hOd.prototype={
$1(d){return new D.Dl(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.br,[A.aft,A.azz])
w(A.S3,B.uN)
w(A.daR,B.uD)
x(B.dc,[A.hO6,A.hO7,A.hO8,A.hO9,A.hOa,A.hOb,A.hOc,A.hOd])
w(A.a0X,B.a8)})()
B.cF(b.typeUniverse,JSON.parse('{"aft":{"br":["B"],"bN":["B"],"br.T":"B","bN.T":"B"},"azz":{"br":["e9"],"bN":["e9"],"br.T":"e9","bN.T":"e9"},"S3":{"k":[],"b":[]},"daR":{"m":["S3"]}}'))
var y=(function rtii(){var x=B.L
return{k:x("mw"),a:x("B"),r:x("jz"),m:x("fS"),E:x("e9"),b:x("Dl?"),e:x("aft?"),d:x("GO?"),f:x("LI?"),w:x("azz?")}})()};
(a=>{a["gyEYlYf7k2iL357FyLvFzvbXzwY="]=a.current})($__dart_deferred_initializers__);