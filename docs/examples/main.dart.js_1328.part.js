((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
kX(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.ah(f,v,v,v,v,v,v,C.V):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.G3(l,r)
if(w==null)w=B.dl(l,r)}else w=g
return new A.Pw(e,d,o,x,k,w,n,p,q,h,j,v,m)},
abC:function abC(d,e){this.a=d
this.b=e},
auC:function auC(d,e){this.a=d
this.b=e},
Pw:function Pw(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
d0n:function d0n(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.cp$=d
_.al$=e
_.c=_.a=null},
hr9:function hr9(){},
hra:function hra(){},
hrb:function hrb(){},
hrc:function hrc(){},
hrd:function hrd(){},
hre:function hre(){},
hrf:function hrf(){},
hrg:function hrg(){},
nd6(){var x=new Float64Array(4)
x[3]=1
return new A.YX(x)},
YX:function YX(d){this.a=d}},E
B=c[0]
C=c[2]
D=c[227]
A=a.updateHolder(c[182],A)
E=c[207]
A.abC.prototype={
k8(d){var x=B.F7(this.a,this.b,d)
x.toString
return x}}
A.auC.prototype={
k8(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.yw(new Float64Array(3)),a3=new B.yw(new Float64Array(3)),a4=A.nd6(),a5=A.nd6(),a6=new B.yw(new Float64Array(3)),a7=new B.yw(new Float64Array(3))
this.a.bc_(a2,a4,a6)
this.b.bc_(a3,a5,a7)
x=1-a8
w=a2.qT(x).av(0,a3.qT(a8))
v=a4.qT(x).av(0,a5.qT(a8))
u=new Float64Array(4)
t=new A.YX(u)
t.hI(v)
t.mY()
s=a6.qT(x).av(0,a7.qT(a8))
x=new Float64Array(16)
v=new B.dY(x)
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
v.pp(x[0],x[1],x[2],1)
return v}}
A.Pw.prototype={
p(){return new A.d0n(null,null)}}
A.d0n.prototype={
mD(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.hr9()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.hra()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.hrb()))
v.db=w.a(d.$3(v.db,v.a.z,new A.hrc()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.hrd()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.hre()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.hrf()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.hrg()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gji(),n=q.CW
n=n==null?p:n.bt(o.gt())
x=q.cx
x=x==null?p:x.bt(o.gt())
w=q.cy
w=w==null?p:w.bt(o.gt())
v=q.db
v=v==null?p:v.bt(o.gt())
u=q.dx
u=u==null?p:u.bt(o.gt())
t=q.dy
t=t==null?p:t.bt(o.gt())
s=q.fr
s=s==null?p:s.bt(o.gt())
r=q.fx
r=r==null?p:r.bt(o.gt())
return B.b1(n,q.a.r,C.C,p,u,w,v,p,p,t,x,s,r,p)}}
A.YX.prototype={
hI(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.eb(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bkw(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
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
mY(){var x,w,v,u=Math.sqrt(this.ga10())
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
ga10(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gag(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
qT(d){var x=new Float64Array(4),w=new A.YX(x)
w.hI(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bp(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcHd(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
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
return new A.YX(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.YX){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga8(d){return B.d0(this.a)},
av(d,e){var x,w=new Float64Array(4),v=new A.YX(w)
v.hI(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
bd(d,e){var x,w=new Float64Array(4),v=new A.YX(w)
v.hI(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
v(d,e){return this.a[e]},
a2(d,e,f){var x=this.a
x.$flags&2&&B.eb(x)
x[e]=f},
N(d){var x=this.a
return B.aB(x[0])+", "+B.aB(x[1])+", "+B.aB(x[2])+" @ "+B.aB(x[3])}}
var z=a.updateTypes(["Cc(@)","JP(@)","abC(@)","auC(@)"])
A.hr9.prototype={
$1(d){return new E.Cc(y.k.a(d),null)},
$S:z+0}
A.hra.prototype={
$1(d){return new D.JP(y.m.a(d),null)},
$S:z+1}
A.hrb.prototype={
$1(d){return new B.Fp(y.r.a(d),null)},
$S:376}
A.hrc.prototype={
$1(d){return new B.Fp(y.r.a(d),null)},
$S:376}
A.hrd.prototype={
$1(d){return new A.abC(y.a.a(d),null)},
$S:z+2}
A.hre.prototype={
$1(d){return new D.JP(y.m.a(d),null)},
$S:z+1}
A.hrf.prototype={
$1(d){return new A.auC(y.E.a(d),null)},
$S:z+3}
A.hrg.prototype={
$1(d){return new E.Cc(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bp,[A.abC,A.auC])
w(A.Pw,B.tv)
w(A.d0n,B.tk)
x(B.da,[A.hr9,A.hra,A.hrb,A.hrc,A.hrd,A.hre,A.hrf,A.hrg])
w(A.YX,B.a8)})()
B.ct(b.typeUniverse,JSON.parse('{"abC":{"bp":["E"],"bM":["E"],"bM.T":"E","bp.T":"E"},"auC":{"bp":["dY"],"bM":["dY"],"bM.T":"dY","bp.T":"dY"},"Pw":{"k":[],"b":[]},"d0n":{"l":["Pw"]}}'))
var y=(function rtii(){var x=B.L
return{k:x("m8"),a:x("E"),r:x("jo"),m:x("fQ"),E:x("dY"),b:x("Cc?"),e:x("abC?"),d:x("Fp?"),f:x("JP?"),w:x("auC?")}})()};
(a=>{a["Swp9iblRLnQY+ilx3v1MsrB120g="]=a.current})($__dart_deferred_initializers__);