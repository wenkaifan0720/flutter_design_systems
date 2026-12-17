((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
ls(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var x,w,v=null
if(i==null)x=f!=null?new B.ai(f,v,v,v,v,v,v,C.V):v
else x=i
if(r!=null||l!=null){w=g==null?v:g.Gs(l,r)
if(w==null)w=B.dp(l,r)}else w=g
return new A.QG(e,d,o,x,k,w,n,p,q,h,j,v,m)},
adj:function adj(d,e){this.a=d
this.b=e},
awW:function awW(d,e){this.a=d
this.b=e},
QG:function QG(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
d7Z:function d7Z(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.c_$=d
_.ak$=e
_.c=_.a=null},
hH9:function hH9(){},
hHa:function hHa(){},
hHb:function hHb(){},
hHc:function hHc(){},
hHd:function hHd(){},
hHe:function hHe(){},
hHf:function hHf(){},
hHg:function hHg(){},
nG2(){var x=new Float64Array(4)
x[3]=1
return new A.a_i(x)},
a_i:function a_i(d){this.a=d}},E
B=c[0]
C=c[2]
D=c[233]
A=a.updateHolder(c[184],A)
E=c[216]
A.adj.prototype={
kf(d){var x=B.FS(this.a,this.b,d)
x.toString
return x}}
A.awW.prototype={
kf(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.z0(new Float64Array(3)),a3=new B.z0(new Float64Array(3)),a4=A.nG2(),a5=A.nG2(),a6=new B.z0(new Float64Array(3)),a7=new B.z0(new Float64Array(3))
this.a.bez(a2,a4,a6)
this.b.bez(a3,a5,a7)
x=1-a8
w=a2.r5(x).au(0,a3.r5(a8))
v=a4.r5(x).au(0,a5.r5(a8))
u=new Float64Array(4)
t=new A.a_i(u)
t.hM(v)
t.n8()
s=a6.r5(x).au(0,a7.r5(a8))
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
v.o5(x[0],x[1],x[2],1)
return v}}
A.QG.prototype={
p(){return new A.d7Z(null,null)}}
A.d7Z.prototype={
mL(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.hH9()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.hHa()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.hHb()))
v.db=w.a(d.$3(v.db,v.a.z,new A.hHc()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.hHd()))
v.dy=x.a(d.$3(v.dy,v.a.as,new A.hHe()))
v.fr=y.w.a(d.$3(v.fr,v.a.at,new A.hHf()))
v.fx=u.a(d.$3(v.fx,v.a.ax,new A.hHg()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.gjp(),n=q.CW
n=n==null?p:n.bv(o.gt())
x=q.cx
x=x==null?p:x.bv(o.gt())
w=q.cy
w=w==null?p:w.bv(o.gt())
v=q.db
v=v==null?p:v.bv(o.gt())
u=q.dx
u=u==null?p:u.bv(o.gt())
t=q.dy
t=t==null?p:t.bv(o.gt())
s=q.fr
s=s==null?p:s.bv(o.gt())
r=q.fx
r=r==null?p:r.bv(o.gt())
return B.b1(n,q.a.r,C.C,p,u,w,v,p,p,t,x,s,r,p)}}
A.a_i.prototype={
hM(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.e4(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
bnt(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.e4(r)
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
t.$flags&2&&B.e4(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
n8(){var x,w,v,u=Math.sqrt(this.ga1W())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.e4(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
ga1W(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gaf(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
r5(d){var x=new Float64Array(4),w=new A.a_i(x)
w.hM(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bn(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcLW(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
h=C.i.bn(g,a4)
x=C.i.bn(d,a1)
w=C.i.bn(e,a2)
v=C.i.bn(f,a3)
u=C.i.bn(g,a3)
t=C.i.bn(e,a1)
s=C.i.bn(f,a4)
r=C.i.bn(d,a2)
q=C.i.bn(g,a2)
p=C.i.bn(f,a1)
o=C.i.bn(d,a3)
n=C.i.bn(e,a4)
m=C.i.bn(g,a1)
l=C.i.bn(d,a4)
k=C.i.bn(e,a3)
j=C.i.bn(f,a2)
i=new Float64Array(4)
i[0]=h+x+w-v
i[1]=u+t+s-r
i[2]=q+p+o-n
i[3]=m-l-k-j
return new A.a_i(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.a_i){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga7(d){return B.d2(this.a)},
au(d,e){var x,w=new Float64Array(4),v=new A.a_i(w)
v.hM(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b9(d,e){var x,w=new Float64Array(4),v=new A.a_i(w)
v.hM(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
v(d,e){return this.a[e]},
a0(d,e,f){var x=this.a
x.$flags&2&&B.e4(x)
x[e]=f},
N(d){var x=this.a
return B.aC(x[0])+", "+B.aC(x[1])+", "+B.aC(x[2])+" @ "+B.aC(x[3])}}
var z=a.updateTypes(["CQ(@)","KJ(@)","adj(@)","awW(@)"])
A.hH9.prototype={
$1(d){return new E.CQ(y.k.a(d),null)},
$S:z+0}
A.hHa.prototype={
$1(d){return new D.KJ(y.m.a(d),null)},
$S:z+1}
A.hHb.prototype={
$1(d){return new B.G7(y.r.a(d),null)},
$S:385}
A.hHc.prototype={
$1(d){return new B.G7(y.r.a(d),null)},
$S:385}
A.hHd.prototype={
$1(d){return new A.adj(y.a.a(d),null)},
$S:z+2}
A.hHe.prototype={
$1(d){return new D.KJ(y.m.a(d),null)},
$S:z+1}
A.hHf.prototype={
$1(d){return new A.awW(y.E.a(d),null)},
$S:z+3}
A.hHg.prototype={
$1(d){return new E.CQ(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bk,[A.adj,A.awW])
w(A.QG,B.tQ)
w(A.d7Z,B.tH)
x(B.d7,[A.hH9,A.hHa,A.hHb,A.hHc,A.hHd,A.hHe,A.hHf,A.hHg])
w(A.a_i,B.a8)})()
B.cz(b.typeUniverse,JSON.parse('{"adj":{"bk":["D"],"bK":["D"],"bk.T":"D","bK.T":"D"},"awW":{"bk":["e1"],"bK":["e1"],"bk.T":"e1","bK.T":"e1"},"QG":{"k":[],"b":[]},"d7Z":{"m":["QG"]}}'))
var y=(function rtii(){var x=B.L
return{k:x("mu"),a:x("D"),r:x("jJ"),m:x("h3"),E:x("e1"),b:x("CQ?"),e:x("adj?"),d:x("G7?"),f:x("KJ?"),w:x("awW?")}})()};
(a=>{a["v0t51s4R5S80ePgJ56qLPZJ1G98="]=a.current})($__dart_deferred_initializers__);