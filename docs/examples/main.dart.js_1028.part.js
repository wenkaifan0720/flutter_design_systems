((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={
jy(d,e,f,g,h,i,j,k,l,m,n,o){var x,w,v=null
if(i==null)x=f!=null?new B.aa(f,v,v,v,v,v,v,C.O):v
else x=i
if(o!=null||l!=null){w=g==null?v:g.IJ(l,o)
if(w==null)w=B.dL(l,o)}else w=g
return new A.FB(e,d,n,x,k,w,h,j,v,m)},
Xd:function Xd(d,e){this.a=d
this.b=e},
a9Q:function a9Q(d,e){this.a=d
this.b=e},
FB:function FB(d,e,f,g,h,i,j,k,l,m){var _=this
_.r=d
_.w=e
_.x=f
_.y=g
_.z=h
_.Q=i
_.c=j
_.d=k
_.e=l
_.a=m},
c8P:function c8P(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.c2$=d
_.aj$=e
_.c=_.a=null},
eBn:function eBn(){},
eBo:function eBo(){},
eBp:function eBp(){},
eBq:function eBq(){},
eBr:function eBr(){},
eBs:function eBs(){},
eBt:function eBt(){},
eBu:function eBu(){},
jKl(){var x=new Float64Array(4)
x[3]=1
return new A.Mp(x)},
Mp:function Mp(d){this.a=d}},D,E
B=c[0]
C=c[2]
A=a.updateHolder(c[172],A)
D=c[189]
E=c[213]
A.Xd.prototype={
j6(d){var x=B.yQ(this.a,this.b,d)
x.toString
return x}}
A.a9Q.prototype={
j6(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.rk(new Float64Array(3)),a3=new B.rk(new Float64Array(3)),a4=A.jKl(),a5=A.jKl(),a6=new B.rk(new Float64Array(3)),a7=new B.rk(new Float64Array(3))
this.a.aUM(a2,a4,a6)
this.b.aUM(a3,a5,a7)
x=1-a8
w=a2.zI(x).aG(0,a3.zI(a8))
v=a4.zI(x).aG(0,a5.zI(a8))
u=new Float64Array(4)
t=new A.Mp(u)
t.ib(v)
t.c5Q()
s=a6.zI(x).aG(0,a7.zI(a8))
x=new Float64Array(16)
v=new B.eH(x)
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
v.ra(x[0],x[1],x[2],1)
return v}}
A.FB.prototype={
p(){return new A.c8P(null,null)}}
A.c8P.prototype={
mj(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.eBn()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.eBo()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.eBp()))
v.db=w.a(d.$3(v.db,v.a.z,new A.eBq()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.eBr()))
w=v.dy
v.a.toString
v.dy=x.a(d.$3(w,null,new A.eBs()))
w=v.fr
v.a.toString
v.fr=y.w.a(d.$3(w,null,new A.eBt()))
w=v.fx
v.a.toString
v.fx=u.a(d.$3(w,null,new A.eBu()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gij(),n=q.CW
n=n==null?p:n.be(o.gq())
x=q.cx
x=x==null?p:x.be(o.gq())
w=q.cy
w=w==null?p:w.be(o.gq())
v=q.db
v=v==null?p:v.be(o.gq())
u=q.dx
u=u==null?p:u.be(o.gq())
t=q.dy
t=t==null?p:t.be(o.gq())
s=q.fr
s=s==null?p:s.be(o.gq())
r=q.fx
r=r==null?p:r.be(o.gq())
return B.aU(n,q.a.r,C.x,p,u,w,v,p,p,t,x,s,r,p)}}
A.Mp.prototype={
ib(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.dK(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
b27(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.dK(r)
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
t.$flags&2&&B.dK(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
c5Q(){var x,w,v,u=Math.sqrt(this.gUP())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.dK(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gUP(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gab(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
zI(d){var x=new Float64Array(4),w=new A.Mp(x)
w.ib(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bl(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcbz(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.bl(g,a4)
x=C.i.bl(d,a1)
w=C.i.bl(e,a2)
v=C.i.bl(f,a3)
u=C.i.bl(g,a3)
t=C.i.bl(e,a1)
s=C.i.bl(f,a4)
r=C.i.bl(d,a2)
q=C.i.bl(g,a2)
p=C.i.bl(f,a1)
o=C.i.bl(d,a3)
n=C.i.bl(e,a4)
m=C.i.bl(g,a1)
l=C.i.bl(d,a4)
k=C.i.bl(e,a3)
j=C.i.bl(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.Mp(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.Mp){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga2(d){return B.cH(this.a)},
aG(d,e){var x,w=new Float64Array(4),v=new A.Mp(w)
v.ib(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
aX(d,e){var x,w=new Float64Array(4),v=new A.Mp(w)
v.ib(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
t(d,e){return this.a[e]},
W(d,e,f){var x=this.a
x.$flags&2&&B.dK(x)
x[e]=f},
D(d){var x=this.a
return B.at(x[0])+", "+B.at(x[1])+", "+B.at(x[2])+" @ "+B.at(x[3])}}
var z=a.updateTypes(["uV(@)","B_(@)","Xd(@)","a9Q(@)"])
A.eBn.prototype={
$1(d){return new D.uV(y.k.a(d),null)},
$S:z+0}
A.eBo.prototype={
$1(d){return new E.B_(y.m.a(d),null)},
$S:z+1}
A.eBp.prototype={
$1(d){return new B.xy(y.r.a(d),null)},
$S:296}
A.eBq.prototype={
$1(d){return new B.xy(y.r.a(d),null)},
$S:296}
A.eBr.prototype={
$1(d){return new A.Xd(y.a.a(d),null)},
$S:z+2}
A.eBs.prototype={
$1(d){return new E.B_(y.m.a(d),null)},
$S:z+1}
A.eBt.prototype={
$1(d){return new A.a9Q(y.E.a(d),null)},
$S:z+3}
A.eBu.prototype={
$1(d){return new D.uV(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.b7,[A.Xd,A.a9Q])
w(A.FB,B.pN)
w(A.c8P,B.p7)
x(B.ck,[A.eBn,A.eBo,A.eBp,A.eBq,A.eBr,A.eBs,A.eBt,A.eBu])
w(A.Mp,B.a0)})()
B.bP(b.typeUniverse,JSON.parse('{"Xd":{"b7":["A"],"bi":["A"],"bi.T":"A","b7.T":"A"},"a9Q":{"b7":["eH"],"bi":["eH"],"bi.T":"eH","b7.T":"eH"},"FB":{"k":[],"b":[]},"c8P":{"l":["FB"]}}'))
var y=(function rtii(){var x=B.G
return{k:x("pB"),a:x("A"),r:x("jM"),m:x("f3"),E:x("eH"),b:x("uV?"),e:x("Xd?"),d:x("xy?"),f:x("B_?"),w:x("a9Q?")}})()};
(a=>{a["XWs4LtogwYGZOMTq0W9BHaPIqH8="]=a.current})($__dart_deferred_initializers__);