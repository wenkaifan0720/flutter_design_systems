((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,A={
kZ(d,e,f,g,h,i,j,k,l,m,n,o){var x,w,v=null
if(i==null)x=f!=null?new B.ae(f,v,v,v,v,v,v,C.P):v
else x=i
if(o!=null||l!=null){w=g==null?v:g.DJ(l,o)
if(w==null)w=B.dg(l,o)}else w=g
return new A.Kv(e,d,n,x,k,w,h,j,v,m)},
a3z:function a3z(d,e){this.a=d
this.b=e},
ajd:function ajd(d,e){this.a=d
this.b=e},
Kv:function Kv(d,e,f,g,h,i,j,k,l,m){var _=this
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
csi:function csi(d,e){var _=this
_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=null
_.e=_.d=$
_.cc$=d
_.ao$=e
_.c=_.a=null},
fbD:function fbD(){},
fbE:function fbE(){},
fbF:function fbF(){},
fbG:function fbG(){},
fbH:function fbH(){},
fbI:function fbI(){},
fbJ:function fbJ(){},
fbK:function fbK(){},
kPL(){var x=new Float64Array(4)
x[3]=1
return new A.SR(x)},
SR:function SR(d){this.a=d}},E
B=c[0]
C=c[2]
D=c[218]
A=a.updateHolder(c[179],A)
E=c[193]
A.a3z.prototype={
j9(d){var x=B.Dc(this.a,this.b,d)
x.toString
return x}}
A.ajd.prototype={
j9(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=new B.vq(new Float64Array(3)),a3=new B.vq(new Float64Array(3)),a4=A.kPL(),a5=A.kPL(),a6=new B.vq(new Float64Array(3)),a7=new B.vq(new Float64Array(3))
this.a.b1S(a2,a4,a6)
this.b.b1S(a3,a5,a7)
x=1-a8
w=a2.pr(x).aM(0,a3.pr(a8))
v=a4.pr(x).aM(0,a5.pr(a8))
u=new Float64Array(4)
t=new A.SR(u)
t.j4(v)
t.mq()
s=a6.pr(x).aM(0,a7.pr(a8))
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
v.rZ(x[0],x[1],x[2],1)
return v}}
A.Kv.prototype={
p(){return new A.csi(null,null)}}
A.csi.prototype={
lF(d){var x,w,v=this,u=y.b
v.CW=u.a(d.$3(v.CW,v.a.w,new A.fbD()))
x=y.f
v.cx=x.a(d.$3(v.cx,v.a.x,new A.fbE()))
w=y.d
v.cy=w.a(d.$3(v.cy,v.a.y,new A.fbF()))
v.db=w.a(d.$3(v.db,v.a.z,new A.fbG()))
v.dx=y.e.a(d.$3(v.dx,v.a.Q,new A.fbH()))
w=v.dy
v.a.toString
v.dy=x.a(d.$3(w,null,new A.fbI()))
w=v.fr
v.a.toString
v.fr=y.w.a(d.$3(w,null,new A.fbJ()))
w=v.fx
v.a.toString
v.fx=u.a(d.$3(w,null,new A.fbK()))},
h(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.giu(),n=q.CW
n=n==null?p:n.bi(o.gt())
x=q.cx
x=x==null?p:x.bi(o.gt())
w=q.cy
w=w==null?p:w.bi(o.gt())
v=q.db
v=v==null?p:v.bi(o.gt())
u=q.dx
u=u==null?p:u.bi(o.gt())
t=q.dy
t=t==null?p:t.bi(o.gt())
s=q.fr
s=s==null?p:s.bi(o.gt())
r=q.fx
r=r==null?p:r.bi(o.gt())
return B.b0(n,q.a.r,C.z,p,u,w,v,p,p,t,x,s,r,p)}}
A.SR.prototype={
j4(d){var x=d.a,w=this.a,v=x[0]
w.$flags&2&&B.e0(w)
w[0]=v
w[1]=x[1]
w[2]=x[2]
w[3]=x[3]},
ba0(d){var x,w,v,u,t,s=d.a,r=s[0],q=s[4],p=s[8],o=0+r+q+p
if(o>0){x=Math.sqrt(o+1)
r=this.a
r.$flags&2&&B.e0(r)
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
t.$flags&2&&B.e0(t)
t[w]=x*0.5
x=0.5/x
t[3]=(s[q+u]-s[p+v])*x
t[v]=(s[r+v]+s[q+w])*x
t[u]=(s[r+u]+s[p+w])*x}},
mq(){var x,w,v,u=Math.sqrt(this.gYe())
if(u===0)return 0
x=1/u
w=this.a
v=w[0]
w.$flags&2&&B.e0(w)
w[0]=v*x
w[1]=w[1]*x
w[2]=w[2]*x
w[3]=w[3]*x
return u},
gYe(){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return w*w+v*v+u*u+t*t},
gah(d){var x=this.a,w=x[0],v=x[1],u=x[2],t=x[3]
return Math.sqrt(w*w+v*v+u*u+t*t)},
pr(d){var x=new Float64Array(4),w=new A.SR(x)
w.j4(this)
x[3]=x[3]*d
x[2]=x[2]*d
x[1]=x[1]*d
x[0]=x[0]*d
return w},
bn(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=this.a,g=h[3],f=h[2],e=h[1],d=h[0],a0=a6.gcpi(),a1=a0[3],a2=a0[2],a3=a0[1],a4=a0[0]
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
return new A.SR(i)},
i(d,e){var x,w,v
if(e==null)return!1
if(e instanceof A.SR){x=this.a
w=x[3]
v=e.a
x=w===v[3]&&x[2]===v[2]&&x[1]===v[1]&&x[0]===v[0]}else x=!1
return x},
ga3(d){return B.cC(this.a)},
aM(d,e){var x,w=new Float64Array(4),v=new A.SR(w)
v.j4(this)
x=e.a
w[0]=w[0]+x[0]
w[1]=w[1]+x[1]
w[2]=w[2]+x[2]
w[3]=w[3]+x[3]
return v},
b3(d,e){var x,w=new Float64Array(4),v=new A.SR(w)
v.j4(this)
x=e.a
w[0]=w[0]-x[0]
w[1]=w[1]-x[1]
w[2]=w[2]-x[2]
w[3]=w[3]-x[3]
return v},
u(d,e){return this.a[e]},
Z(d,e,f){var x=this.a
x.$flags&2&&B.e0(x)
x[e]=f},
I(d){var x=this.a
return B.ax(x[0])+", "+B.ax(x[1])+", "+B.ax(x[2])+" @ "+B.ax(x[3])}}
var z=a.updateTypes(["yG(@)","Fv(@)","a3z(@)","ajd(@)"])
A.fbD.prototype={
$1(d){return new E.yG(y.k.a(d),null)},
$S:z+0}
A.fbE.prototype={
$1(d){return new D.Fv(y.m.a(d),null)},
$S:z+1}
A.fbF.prototype={
$1(d){return new B.BK(y.r.a(d),null)},
$S:334}
A.fbG.prototype={
$1(d){return new B.BK(y.r.a(d),null)},
$S:334}
A.fbH.prototype={
$1(d){return new A.a3z(y.a.a(d),null)},
$S:z+2}
A.fbI.prototype={
$1(d){return new D.Fv(y.m.a(d),null)},
$S:z+1}
A.fbJ.prototype={
$1(d){return new A.ajd(y.E.a(d),null)},
$S:z+3}
A.fbK.prototype={
$1(d){return new E.yG(y.k.a(d),null)},
$S:z+0};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.bf,[A.a3z,A.ajd])
w(A.Kv,B.qh)
w(A.csi,B.q8)
x(B.cS,[A.fbD,A.fbE,A.fbF,A.fbG,A.fbH,A.fbI,A.fbJ,A.fbK])
w(A.SR,B.a0)})()
B.ck(b.typeUniverse,JSON.parse('{"a3z":{"bf":["E"],"bq":["E"],"bq.T":"E","bf.T":"E"},"ajd":{"bf":["eY"],"bq":["eY"],"bq.T":"eY","bf.T":"eY"},"Kv":{"k":[],"b":[]},"csi":{"l":["Kv"]}}'))
var y=(function rtii(){var x=B.K
return{k:x("kY"),a:x("E"),r:x("im"),m:x("fb"),E:x("eY"),b:x("yG?"),e:x("a3z?"),d:x("BK?"),f:x("Fv?"),w:x("ajd?")}})()};
(a=>{a["kH89xdcAl+jay24cVMrrehEiK9s="]=a.current})($__dart_deferred_initializers__);