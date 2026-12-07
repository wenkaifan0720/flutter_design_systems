((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
kW(d,e,f,g,h,i,j,k,l,m,n,o){var x,w,v=null
if(i==null)x=f!=null?new B.ae(f,v,v,v,v,v,v,C.R):v
else x=i
if(o!=null||l!=null){w=g==null?v:g.Dz(l,o)
if(w==null)w=B.dj(l,o)}else w=g
return new A.Kn(e,d,n,x,k,w,h,j,v,m)},
a3_:function a3_(d,e){this.a=d
this.b=e},
aiL:function aiL(d,e){this.a=d
this.b=e},
Kn:function Kn(d,e,f,g,h,i,j,k,l,m){var _=this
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
cqX:function cqX(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.cf$=d
_.ao$=e
_.c=_.a=null},
f83:function f83(){},
f84:function f84(){},
f85:function f85(){},
f86:function f86(){},
f87:function f87(){},
f88:function f88(){},
f89:function f89(){},
f8a:function f8a(){},
kI9(){var x=new Float64Array(4)
x[3]=1
return new A.Sn(x)},
Sn:function Sn(d){this.a=d}},E
B=c[0]
C=c[2]
D=c[212]
A=a.updateHolder(c[172],A)
E=c[185]
A.a3_.prototype={
j8(d){var x=B.D2(this.a,this.b,d)
x.toString
return x}}
A.aiL.prototype={
j8(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.vp(new Float64Array(3)),a3=new B.vp(new Float64Array(3)),a4=A.kI9(),a5=A.kI9(),a6=new B.vp(new Float64Array(3)),a7=new B.vp(new Float64Array(3))
this.a.b0r(a2,a4,a6)
this.b.b0r(a3,a5,a7)
x=1-a8
w=a2.po(x).aN(0,a3.po(a8))
v=a4.po(x).aN(0,a5.po(a8))
u=new Float64Array(4)
t=new A.Sn(u)
t.j6(v)
t.mk()
s=a6.po(x).aN(0,a7.po(a8))
x=new Float64Array(16)
v=new B.eV(x)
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
v.rO(x[0],x[1],x[2],1)
return v}}
A.Kn.prototype={
p(){return new A.cqX(null,null)}}
A.cqX.prototype={
lB(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.f83()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.f84()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.f85()))
v.db=w.a(d.$3(v.db,v.a.z,new A.f86()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.f87()))
w=v.dy
v.a.toString
v.dy=x.a(d.$3(w,null,new A.f88()))
w=v.fr
v.a.toString
v.fr=y.w.a(d.$3(w,null,new A.f89()))
w=v.fx
v.a.toString
v.fx=u.a(d.$3(w,null,new A.f8a()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.giy(),n=q.CW
n=n==null?p:n.bn(o.gu())
x=q.cx
x=x==null?p:x.bn(o.gu())
w=q.cy
w=w==null?p:w.bn(o.gu())
v=q.db
v=v==null?p:v.bn(o.gu())
u=q.dx
u=u==null?p:u.bn(o.gu())
t=q.dy
t=t==null?p:t.bn(o.gu())
s=q.fr
s=s==null?p:s.bn(o.gu())
r=q.fx
r=r==null?p:r.bn(o.gu())
return B.b_(n,q.a.r,C.y,p,u,w,v,p,p,t,x,s,r,p)}}
A.Sn.prototype={
j6(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.dY(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
b8L(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.dY(r)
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
t.$flags&2&&B.dY(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
mk(){var x,w,v,u=Math.sqrt(this.gXL())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.dY(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gXL(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gag(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
po(d){var x=new Float64Array(4),w=new A.Sn(x)
w.j6(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bd(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcnL(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.bd(g,a4)
x=C.i.bd(d,a1)
w=C.i.bd(e,a2)
v=C.i.bd(f,a3)
u=C.i.bd(g,a3)
t=C.i.bd(e,a1)
s=C.i.bd(f,a4)
r=C.i.bd(d,a2)
q=C.i.bd(g,a2)
p=C.i.bd(f,a1)
o=C.i.bd(d,a3)
n=C.i.bd(e,a4)
m=C.i.bd(g,a1)
l=C.i.bd(d,a4)
k=C.i.bd(e,a3)
j=C.i.bd(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.Sn(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.Sn){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga2(d){return B.cC(this.a)},
aN(d,e){var x,w=new Float64Array(4),v=new A.Sn(w)
v.j6(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b3(d,e){var x,w=new Float64Array(4),v=new A.Sn(w)
v.j6(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
t(d,e){return this.a[e]},
Z(d,e,f){var x=this.a
x.$flags&2&&B.dY(x)
x[e]=f},
I(d){var x=this.a
return B.ax(x[0])+", "+B.ax(x[1])+", "+B.ax(x[2])+" @ "+B.ax(x[3])}}
var z=a.updateTypes(["yy(@)","Fo(@)","a3_(@)","aiL(@)"])
A.f83.prototype={
$1(d){return new E.yy(y.k.a(d),null)},
$S:z+0}
A.f84.prototype={
$1(d){return new D.Fo(y.m.a(d),null)},
$S:z+1}
A.f85.prototype={
$1(d){return new B.Bz(y.r.a(d),null)},
$S:288}
A.f86.prototype={
$1(d){return new B.Bz(y.r.a(d),null)},
$S:288}
A.f87.prototype={
$1(d){return new A.a3_(y.a.a(d),null)},
$S:z+2}
A.f88.prototype={
$1(d){return new D.Fo(y.m.a(d),null)},
$S:z+1}
A.f89.prototype={
$1(d){return new A.aiL(y.E.a(d),null)},
$S:z+3}
A.f8a.prototype={
$1(d){return new E.yy(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bf,[A.a3_,A.aiL])
w(A.Kn,B.qL)
w(A.cqX,B.q1)
x(B.cV,[A.f83,A.f84,A.f85,A.f86,A.f87,A.f88,A.f89,A.f8a])
w(A.Sn,B.Z)})()
B.cr(b.typeUniverse,JSON.parse('{"a3_":{"bf":["E"],"bs":["E"],"bs.T":"E","bf.T":"E"},"aiL":{"bf":["eV"],"bs":["eV"],"bs.T":"eV","bf.T":"eV"},"Kn":{"k":[],"b":[]},"cqX":{"l":["Kn"]}}'))
var y=(function rtii(){var x=B.I
return{k:x("kV"),a:x("E"),r:x("iz"),m:x("fa"),E:x("eV"),b:x("yy?"),e:x("a3_?"),d:x("Bz?"),f:x("Fo?"),w:x("aiL?")}})()};
(a=>{a["HiFJK4yozf2l14A61WrAs5HLTC4="]=a.current})($__dart_deferred_initializers__);