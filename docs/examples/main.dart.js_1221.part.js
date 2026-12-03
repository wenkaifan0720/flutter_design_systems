((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
kX(d,e,f,g,h,i,j,k,l,m,n,o){var x,w,v=null
if(i==null)x=f!=null?new B.ae(f,v,v,v,v,v,v,C.R):v
else x=i
if(o!=null||l!=null){w=g==null?v:g.DE(l,o)
if(w==null)w=B.dh(l,o)}else w=g
return new A.Ku(e,d,n,x,k,w,h,j,v,m)},
a3f:function a3f(d,e){this.a=d
this.b=e},
aiI:function aiI(d,e){this.a=d
this.b=e},
Ku:function Ku(d,e,f,g,h,i,j,k,l,m){var _=this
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
crW:function crW(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.cf$=d
_.ao$=e
_.c=_.a=null},
f9G:function f9G(){},
f9H:function f9H(){},
f9I:function f9I(){},
f9J:function f9J(){},
f9K:function f9K(){},
f9L:function f9L(){},
f9M:function f9M(){},
f9N:function f9N(){},
kJm(){var x=new Float64Array(4)
x[3]=1
return new A.Sy(x)},
Sy:function Sy(d){this.a=d}},E
B=c[0]
C=c[2]
D=c[216]
A=a.updateHolder(c[176],A)
E=c[189]
A.a3f.prototype={
ja(d){var x=B.D8(this.a,this.b,d)
x.toString
return x}}
A.aiI.prototype={
ja(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.vt(new Float64Array(3)),a3=new B.vt(new Float64Array(3)),a4=A.kJm(),a5=A.kJm(),a6=new B.vt(new Float64Array(3)),a7=new B.vt(new Float64Array(3))
this.a.b16(a2,a4,a6)
this.b.b16(a3,a5,a7)
x=1-a8
w=a2.pt(x).aN(0,a3.pt(a8))
v=a4.pt(x).aN(0,a5.pt(a8))
u=new Float64Array(4)
t=new A.Sy(u)
t.iT(v)
t.mo()
s=a6.pt(x).aN(0,a7.pt(a8))
x=new Float64Array(16)
v=new B.eY(x)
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
v.rY(x[0],x[1],x[2],1)
return v}}
A.Ku.prototype={
p(){return new A.crW(null,null)}}
A.crW.prototype={
lC(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.f9G()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.f9H()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.f9I()))
v.db=w.a(d.$3(v.db,v.a.z,new A.f9J()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.f9K()))
w=v.dy
v.a.toString
v.dy=x.a(d.$3(w,null,new A.f9L()))
w=v.fr
v.a.toString
v.fr=y.w.a(d.$3(w,null,new A.f9M()))
w=v.fx
v.a.toString
v.fx=u.a(d.$3(w,null,new A.f9N()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.giB(),n=q.CW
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
return B.b0(n,q.a.r,C.y,p,u,w,v,p,p,t,x,s,r,p)}}
A.Sy.prototype={
iT(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.dY(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
b9z(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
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
mo(){var x,w,v,u=Math.sqrt(this.gY9())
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
gY9(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gag(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
pt(d){var x=new Float64Array(4),w=new A.Sy(x)
w.iT(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bc(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcpA(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.bc(g,a4)
x=C.i.bc(d,a1)
w=C.i.bc(e,a2)
v=C.i.bc(f,a3)
u=C.i.bc(g,a3)
t=C.i.bc(e,a1)
s=C.i.bc(f,a4)
r=C.i.bc(d,a2)
q=C.i.bc(g,a2)
p=C.i.bc(f,a1)
o=C.i.bc(d,a3)
n=C.i.bc(e,a4)
m=C.i.bc(g,a1)
l=C.i.bc(d,a4)
k=C.i.bc(e,a3)
j=C.i.bc(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.Sy(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.Sy){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga2(d){return B.cC(this.a)},
aN(d,e){var x,w=new Float64Array(4),v=new A.Sy(w)
v.iT(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b3(d,e){var x,w=new Float64Array(4),v=new A.Sy(w)
v.iT(this)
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
return B.au(x[0])+", "+B.au(x[1])+", "+B.au(x[2])+" @ "+B.au(x[3])}}
var z=a.updateTypes(["yJ(@)","Fu(@)","a3f(@)","aiI(@)"])
A.f9G.prototype={
$1(d){return new E.yJ(y.k.a(d),null)},
$S:z+0}
A.f9H.prototype={
$1(d){return new D.Fu(y.m.a(d),null)},
$S:z+1}
A.f9I.prototype={
$1(d){return new B.BB(y.r.a(d),null)},
$S:302}
A.f9J.prototype={
$1(d){return new B.BB(y.r.a(d),null)},
$S:302}
A.f9K.prototype={
$1(d){return new A.a3f(y.a.a(d),null)},
$S:z+2}
A.f9L.prototype={
$1(d){return new D.Fu(y.m.a(d),null)},
$S:z+1}
A.f9M.prototype={
$1(d){return new A.aiI(y.E.a(d),null)},
$S:z+3}
A.f9N.prototype={
$1(d){return new E.yJ(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bf,[A.a3f,A.aiI])
w(A.Ku,B.qO)
w(A.crW,B.q7)
x(B.cT,[A.f9G,A.f9H,A.f9I,A.f9J,A.f9K,A.f9L,A.f9M,A.f9N])
w(A.Sy,B.W)})()
B.cj(b.typeUniverse,JSON.parse('{"a3f":{"bf":["E"],"bt":["E"],"bt.T":"E","bf.T":"E"},"aiI":{"bf":["eY"],"bt":["eY"],"bt.T":"eY","bf.T":"eY"},"Ku":{"k":[],"b":[]},"crW":{"l":["Ku"]}}'))
var y=(function rtii(){var x=B.I
return{k:x("kW"),a:x("E"),r:x("iC"),m:x("fc"),E:x("eY"),b:x("yJ?"),e:x("a3f?"),d:x("BB?"),f:x("Fu?"),w:x("aiI?")}})()};
(a=>{a["0CRfh008WWxgwKUnqy7Sz1L35wM="]=a.current})($__dart_deferred_initializers__);