((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
kw(d,e,f,g,h,i,j,k,l,m,n,o,p,q){var x,w,v=null
if(i==null)x=f!=null?new B.ac(f,v,v,v,v,v,v,C.Q):v
else x=i
if(q!=null||l!=null){w=g==null?v:g.DP(l,q)
if(w==null)w=B.da(l,q)}else w=g
return new A.KK(e,d,n,x,k,w,o,p,h,j,v,m)},
a43:function a43(d,e){this.a=d
this.b=e},
ajI:function ajI(d,e){this.a=d
this.b=e},
KK:function KK(d,e,f,g,h,i,j,k,l,m,n,o){var _=this
_.r=d
_.w=e
_.x=f
_.y=g
_.z=h
_.Q=i
_.at=j
_.ax=k
_.c=l
_.d=m
_.e=n
_.a=o},
ctj:function ctj(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.cc$=d
_.al$=e
_.c=_.a=null},
fe4:function fe4(){},
fe5:function fe5(){},
fe6:function fe6(){},
fe7:function fe7(){},
fe8:function fe8(){},
fe9:function fe9(){},
fea:function fea(){},
feb:function feb(){},
kUn(){var x=new Float64Array(4)
x[3]=1
return new A.Tj(x)},
Tj:function Tj(d){this.a=d}},E
B=c[0]
C=c[2]
D=c[225]
A=a.updateHolder(c[184],A)
E=c[200]
A.a43.prototype={
jb(d){var x=B.Dk(this.a,this.b,d)
x.toString
return x}}
A.ajI.prototype={
jb(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.vx(new Float64Array(3)),a3=new B.vx(new Float64Array(3)),a4=A.kUn(),a5=A.kUn(),a6=new B.vx(new Float64Array(3)),a7=new B.vx(new Float64Array(3))
this.a.b21(a2,a4,a6)
this.b.b21(a3,a5,a7)
x=1-a8
w=a2.pu(x).aI(0,a3.pu(a8))
v=a4.pu(x).aI(0,a5.pu(a8))
u=new Float64Array(4)
t=new A.Tj(u)
t.j6(v)
t.mq()
s=a6.pu(x).aI(0,a7.pu(a8))
x=new Float64Array(16)
v=new B.eZ(x)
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
v.t3(x[0],x[1],x[2],1)
return v}}
A.KK.prototype={
p(){return new A.ctj(null,null)}}
A.ctj.prototype={
lF(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.fe4()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.fe5()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.fe6()))
v.db=w.a(d.$3(v.db,v.a.z,new A.fe7()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.fe8()))
w=v.dy
v.a.toString
v.dy=x.a(d.$3(w,null,new A.fe9()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.fea()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.feb()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.giv(),n=q.CW
n=n==null?p:n.bk(o.gt())
x=q.cx
x=x==null?p:x.bk(o.gt())
w=q.cy
w=w==null?p:w.bk(o.gt())
v=q.db
v=v==null?p:v.bk(o.gt())
u=q.dx
u=u==null?p:u.bk(o.gt())
t=q.dy
t=t==null?p:t.bk(o.gt())
s=q.fr
s=s==null?p:s.bk(o.gt())
r=q.fx
r=r==null?p:r.bk(o.gt())
return B.b1(n,q.a.r,C.A,p,u,w,v,p,p,t,x,s,r,p)}}
A.Tj.prototype={
j6(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.e3(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
baa(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.e3(r)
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
t.$flags&2&&B.e3(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
mq(){var x,w,v,u=Math.sqrt(this.gYk())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.e3(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gYk(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gae(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
pu(d){var x=new Float64Array(4),w=new A.Tj(x)
w.j6(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bl(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcqs(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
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
return new A.Tj(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.Tj){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga3(d){return B.cD(this.a)},
aI(d,e){var x,w=new Float64Array(4),v=new A.Tj(w)
v.j6(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b1(d,e){var x,w=new Float64Array(4),v=new A.Tj(w)
v.j6(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
u(d,e){return this.a[e]},
Y(d,e,f){var x=this.a
x.$flags&2&&B.e3(x)
x[e]=f},
I(d){var x=this.a
return B.ay(x[0])+", "+B.ay(x[1])+", "+B.ay(x[2])+" @ "+B.ay(x[3])}}
var z=a.updateTypes(["yR(@)","FI(@)","a43(@)","ajI(@)"])
A.fe4.prototype={
$1(d){return new E.yR(y.k.a(d),null)},
$S:z+0}
A.fe5.prototype={
$1(d){return new D.FI(y.m.a(d),null)},
$S:z+1}
A.fe6.prototype={
$1(d){return new B.BT(y.r.a(d),null)},
$S:337}
A.fe7.prototype={
$1(d){return new B.BT(y.r.a(d),null)},
$S:337}
A.fe8.prototype={
$1(d){return new A.a43(y.a.a(d),null)},
$S:z+2}
A.fe9.prototype={
$1(d){return new D.FI(y.m.a(d),null)},
$S:z+1}
A.fea.prototype={
$1(d){return new A.ajI(y.E.a(d),null)},
$S:z+3}
A.feb.prototype={
$1(d){return new E.yR(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bg,[A.a43,A.ajI])
w(A.KK,B.qn)
w(A.ctj,B.qe)
x(B.cT,[A.fe4,A.fe5,A.fe6,A.fe7,A.fe8,A.fe9,A.fea,A.feb])
w(A.Tj,B.a0)})()
B.cl(b.typeUniverse,JSON.parse('{"a43":{"bg":["E"],"br":["E"],"br.T":"E","bg.T":"E"},"ajI":{"bg":["eZ"],"br":["eZ"],"br.T":"eZ","bg.T":"eZ"},"KK":{"k":[],"b":[]},"ctj":{"l":["KK"]}}'))
var y=(function rtii(){var x=B.K
return{k:x("l0"),a:x("E"),r:x("ip"),m:x("ff"),E:x("eZ"),b:x("yR?"),e:x("a43?"),d:x("BT?"),f:x("FI?"),w:x("ajI?")}})()};
(a=>{a["Lzt8MedA0xNc4F036ko+QE0rcCI="]=a.current})($__dart_deferred_initializers__);